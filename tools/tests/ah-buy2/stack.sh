#!/bin/bash
# AH-BUY-2: private DB + DSConnect + DSSearch + patched bot copy. DSGame is NOT started here: the test runner owns it
# (it has to kill and restart it). Run from the repo root: stack.sh up <map_extra_conf> | stack.sh down
# Ports: db 33931, auth 55331, data 55330, view 55101, search 55102, msg 55103, map udp 56335. Never touches the live server.
set -e
H=tmp/hl2; BIN="/c/Program Files/MariaDB 12.3/bin"
pidof_port() { netstat -ano | grep -E "[:.]$1 .*LISTEN" | awk '{print $NF}' | head -1; }
if [ "$1" = down ]; then
  for p in $(tr -d '\r' < $H/pids.txt 2>/dev/null); do taskkill //PID $p //F >/dev/null 2>&1 || true; done
  sleep 3; echo "listeners left: $(netstat -ano | grep LISTEN | grep -cE ':(33931|55330|55331|55101|55102|55103) ')"; exit 0
fi
EXTRA=$2
rm -rf $H && mkdir -p $H/run/conf $H/run/log $H/evidence $H/out
PW="h$(python -c 'import os,hashlib;print(hashlib.sha256(os.urandom(32)).hexdigest()[:20])')"; echo $PW > $H/.pw
"$BIN/mariadb-install-db.exe" --datadir=$PWD/$H/data --port=33931 --password=$PW >/dev/null 2>&1
(nohup "$BIN/mariadbd.exe" --no-defaults --datadir=$PWD/$H/data --port=33931 --bind-address=127.0.0.1 --skip-name-resolve --default-storage-engine=InnoDB --max-allowed-packet=256M --console > $H/evidence/mariadb.log 2>&1 &)
for i in $(seq 1 40); do (echo > /dev/tcp/127.0.0.1/33931) 2>/dev/null && break; sleep 1; done
cat > $H/mq.sh <<EOS
#!/bin/bash
cd "$PWD"
exec "$BIN/mariadb.exe" -h127.0.0.1 -P33931 -uroot "-p\$(cat $H/.pw)" --max-allowed-packet=256M "\${@:2}" \$1
EOS
chmod +x $H/mq.sh
echo "CREATE DATABASE dsph CHARACTER SET utf8mb3;" | $H/mq.sh ""
for f in sql/*.sql; do $H/mq.sh dsph < $f > $H/evidence/imp.tmp 2>&1 || echo "ERR $f: $(head -c 150 $H/evidence/imp.tmp)" >> $H/evidence/import_errors.txt; done
$H/mq.sh dsph < sql/slices/ah-cancel-consumer/ah_cancel_return_v2.sql
$H/mq.sh dsph < sql/slices/ah-buy-1/ah_purchase_return.sql
$H/mq.sh dsph < sql/slices/ah-rc/ah_recovery_audit.sql
R=$H/run
for f in login_darkstar map_darkstar search_server lan_config packet_darkstar_tcp packet_darkstar_udp server_message server_message_fr; do cp conf/$f.conf $R/conf/; done
python - <<PY
import re,os
R="$R"; PW="$PW"
def edit(name, pairs):
    p=os.path.join(R,"conf",name); t=open(p,encoding="utf8").read()
    for k,v in pairs.items():
        t,n=re.subn(r"(?m)^(\s*%s\s*:\s*).*$"%re.escape(k), lambda m: m.group(1)+str(v), t); assert n>=1,(name,k)
    open(p,"w",encoding="utf8").write(t)
db={"mysql_host":"127.0.0.1","mysql_port":33931,"mysql_login":"root","mysql_password":PW,"mysql_database":"dsph"}
edit("login_darkstar.conf",dict(db,login_data_port=55330,login_view_port=55101,login_auth_port=55331,search_server_port=55102,msg_server_port=55103,login_data_ip="127.0.0.1",login_view_ip="127.0.0.1",login_auth_ip="127.0.0.1"))
edit("map_darkstar.conf",dict(db,map_port=56335,msg_server_port=55103))
edit("search_server.conf",dict(db,expire_auctions=1,expire_days=30,expire_interval=5))
edit("lan_config.conf",dict(map_lan_port=55999,login_lan_port=55998))
PY
cat "$EXTRA" >> $R/conf/map_darkstar.conf
cp ${MAP_EXE:-tmp/mapbuild/out/DSGame-server_64.exe} $R/DSGame-server_64.exe; cp /d/Claude/dsp-branches/DSConnect-server_64.exe $R/; cp ${SEARCH_EXE:-tmp/searchbuild/out/DSSearch-server_64.exe} $R/DSSearch-server_64.exe
cp libmariadb64.dll lua51_64.dll libzmq_64.dll libzmq-d_64.dll compress.dat decompress.dat $R/
cmd //c "mklink /J tmp\\hl2\\run\\scripts scripts" >/dev/null; cmd //c "mklink /J tmp\\hl2\\run\\navmeshes navmeshes" >/dev/null
echo "UPDATE zone_settings SET zoneip='127.0.0.1', zoneport=56335;" | $H/mq.sh dsph
( cd $R && (nohup ./DSConnect-server_64.exe > ../evidence/connect.log 2>&1 &) && (nohup ./DSSearch-server_64.exe > ../evidence/search.log 2>&1 &) )
# patched private copy of the bot (the user's repo is only read)
X=$H/xibot; mkdir -p $X; ( cd /d/Claude/FFXI-Tools/headless-research/xiheadless-dsp && tar --exclude=./bin --exclude=./obj --exclude=./out --exclude=./.claude --exclude=./.git --exclude=./state --exclude=./docs -cf - . ) | tar -xf - -C $X
( cd $X && python - <<'PY'
p="Net/LobbyClient.cs"; t=open(p,encoding="utf8").read()
for port,name in ((54231,"XI_PORT_AUTH"),(54230,"XI_PORT_DATA"),(54001,"XI_PORT_VIEW")):
    t=t.replace("_serverIp, %d)"%port,'_serverIp, int.Parse(Environment.GetEnvironmentVariable("%s") ?? "%d"))'%(name,port))
    t=t.replace("tcp.Connect(_serverIp, %d)"%port,'tcp.Connect(_serverIp, int.Parse(Environment.GetEnvironmentVariable("%s") ?? "%d"))'%(name,port))
open(p,"w",encoding="utf8").write(t)
# test-only replay: send_raw id=0x7FE re-transmits the last datagram that carried an 0x04E sub-packet, byte for byte
p="Net/MapConnection.cs"; t=open(p,encoding="utf8").read()
a="    void SendQueued(uint timeNow)\n    {"
assert a in t
t=t.replace(a,"""    byte[] _lastAh;
    public static Action? Replayer;

"""+a,1)
a="        try { Tx(outPkt); } catch { }"
assert a in t
t=t.replace(a,"""        if (batch.Exists(sp => (BinaryPrimitives.ReadUInt16LittleEndian(sp) & 0x1FF) == 0x04E)) { _lastAh = outPkt; Replayer = () => Tx(_lastAh!); }
"""+a,1)
open(p,"w",encoding="utf8").write(t)
p="Mcp/McpBrain.cs"; t=open(p,encoding="utf8").read()
a="public string SendRaw(int id, string bodyHex) { "
assert a in t
t=t.replace(a,a+'if (id == 0x7FE) { Net.MapConnection.Replayer?.Invoke(); return Json(new { ok = true, replay = true }); } ',1)
open(p,"w",encoding="utf8").write(t)
PY
dotnet build XiHeadless.csproj -c Release -o out/mcp --nologo -v q 2>&1 | tail -2 )
sleep 5
: > $H/pids.txt
for pt in 33931 55331 55102; do pidof_port $pt >> $H/pids.txt; done
sort -u $H/pids.txt -o $H/pids.txt; echo "pids: $(tr '\n' ' ' < $H/pids.txt)"
