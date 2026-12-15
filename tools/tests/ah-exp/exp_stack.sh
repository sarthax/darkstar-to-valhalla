#!/bin/bash
# Disposable DB + search server for AH expiry qualification. Run from the repo root.
#   exp_stack.sh up <DSSearch exe>   |   exp_stack.sh down   (stops only pids recorded in tmp/ex/pids.txt)
# Ports: db 33951 only (search server opens no listener we use). Never touches the live server.
set -e
H=tmp/ex; BIN="/c/Program Files/MariaDB 12.3/bin"
if [ "$1" = down ]; then
  for p in $(cat $H/pids.txt 2>/dev/null); do taskkill //PID $p //F >/dev/null 2>&1 || true; done
  sleep 3; echo "db listener left: $(netstat -ano | grep LISTEN | grep -c ':33951 ')"; exit 0
fi
rm -rf $H && mkdir -p $H/run/conf $H/run/log $H/evidence $H/out
PW="h$(python -c 'import os,hashlib;print(hashlib.sha256(os.urandom(32)).hexdigest()[:20])')"; echo $PW > $H/.pw
"$BIN/mariadb-install-db.exe" --datadir=$PWD/$H/data --port=33951 --password=$PW >/dev/null 2>&1
(nohup "$BIN/mariadbd.exe" --no-defaults --datadir=$PWD/$H/data --port=33951 --bind-address=127.0.0.1 --skip-name-resolve --default-storage-engine=InnoDB --max-allowed-packet=256M --console > $H/evidence/mariadb.log 2>&1 &)
for i in $(seq 1 40); do (echo > /dev/tcp/127.0.0.1/33951) 2>/dev/null && break; sleep 1; done
cat > $H/mq.sh <<EOS
#!/bin/bash
cd "$PWD"
exec "$BIN/mariadb.exe" -h127.0.0.1 -P33951 -uroot "-p\$(cat $H/.pw)" --max-allowed-packet=256M "\${@:2}" \$1
EOS
chmod +x $H/mq.sh
echo "CREATE DATABASE dsph CHARACTER SET utf8mb3;" | $H/mq.sh ""
for f in item_basic chars auction_house delivery_box triggers; do $H/mq.sh dsph < sql/$f.sql > $H/evidence/imp_$f.txt 2>&1 || echo "ERR $f: $(head -c 200 $H/evidence/imp_$f.txt)" >> $H/evidence/import_errors.txt; done
cp conf/search_server.conf $H/run/conf/
python - <<PY
import re
p="$H/run/conf/search_server.conf"; t=open(p,encoding="utf8").read()
for k,v in dict(mysql_port=33951,mysql_password="$PW",mysql_database="dsph",expire_days=0,expire_interval=8).items():
    t,n=re.subn(r"(?m)^(\s*%s\s*:\s*).*$"%k, lambda m:m.group(1)+str(v), t); assert n==1,k
open(p,"w",encoding="utf8").write(t)
PY
cp "$2" $H/run/DSSearch.exe; cp libmariadb64.dll lua51_64.dll libzmq_64.dll libzmq-d_64.dll $H/run/ 2>/dev/null || true
( cd $H/run && (nohup ./DSSearch.exe > ../evidence/search.log 2>&1 &) ); sleep 6
: > $H/pids.txt
netstat -ano | grep -E "[:.]33951 .*LISTEN" | awk '{print $NF}' | head -1 >> $H/pids.txt
powershell -c "Get-CimInstance Win32_Process -Filter \"name='DSSearch.exe'\" | ? {\$_.ExecutablePath -like '*tmp*ex*run*'} | % {\$_.ProcessId}" >> $H/pids.txt
echo "pids: $(tr '\n' ' ' < $H/pids.txt)"; head -c 400 $H/evidence/import_errors.txt 2>/dev/null; tail -3 $H/evidence/search.log | cut -c1-150
