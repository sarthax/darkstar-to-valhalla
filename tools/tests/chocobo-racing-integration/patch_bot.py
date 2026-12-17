"""Add two diagnostics to the PRIVATE copy of the XIHeadless test client (never to the user's repository):
a raw_send tool, and event_trace entries for the server packets the racing checks read."""
import sys
from pathlib import Path

root = Path(sys.argv[1])
assert "tmp" in root.resolve().parts, "private copy only"


def edit(name, anchor, text):
    path = root / name
    source = path.read_text(encoding="utf-8")
    assert source.count(anchor) == 1, (name, anchor)
    path.write_text(source.replace(anchor, text), encoding="utf-8")


edit("Game/PacketParsers.cs", "    static void DispatchInner(int id, ReadOnlySpan<byte> sub, WorldState w)\n    {\n",
     "    static void DispatchInner(int id, ReadOnlySpan<byte> sub, WorldState w)\n    {\n"
     "        if (id is 0x2A or 0x36 or 0x52 or 0x5C or 0x5D or 0x69 or 0x73 or 0x74)\n"
     "            w.AddEventTrace(\"in\", id, 0, 0, 0, Array.Empty<uint>(), sub);\n")
edit("Capabilities/Events.cs", "    public async Task UpdateEvent(",
     "    public void SendRaw(byte[] packet) => s.Enqueue(packet);\n\n    public async Task UpdateEvent(")
edit("Mcp/McpBrain.cs", "    [McpServerTool(Name = \"event_trace\"",
     "    [McpServerTool(Name = \"raw_send\"), Description(\"Diagnostics: send one sub-packet with the given id and hex body.\")]\n"
     "    public string RawSend(int id, string hex)\n    {\n"
     "        var body = Convert.FromHexString(hex);\n"
     "        var packet = new byte[4 + body.Length];\n"
     "        XiHeadless.Net.SubPacket.WriteHeader(packet, id);\n"
     "        body.CopyTo(packet, 4);\n"
     "        ((XiHeadless.Capabilities.Events)c.Events).SendRaw(packet);\n"
     "        return Json(new { ok = true });\n    }\n\n"
     "    [McpServerTool(Name = \"event_trace\"")
