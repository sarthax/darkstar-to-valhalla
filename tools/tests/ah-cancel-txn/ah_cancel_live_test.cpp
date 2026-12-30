// AH-TXN-1B live runtime qualification client (NOT RUN until the owner authorizes it).
// The REAL src/map/utils/ah_cancel_repository.cpp on the REAL managed wrapper and the REAL
// x64 MariaDB client, talking through the fault-injection proxy to a DISPOSABLE instance.
// Synthetic tables only. Usage: ah_cancel_live_test <scenario> <port> <user> <password> <db> [id] [variant]
// Output: "FACT key=value" lines; "SYNC name" lines wait for a line on stdin.
#include "../../../src/common/showmsg.h"
#include "../../../src/common/sql.h"
#include "../../../src/common/taskmgr.h"
#include "../../../src/map/utils/ah_cancel_repository.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <iostream>
#include <string>

int32 _vShowMessage(MSGTYPE, const std::string&) { return 0; }

using namespace ah_cancel;

static const char *g_user, *g_pw, *g_db;
static unsigned g_port;

static void fact(const std::string& k, const std::string& v) { printf("FACT %s=%s\n", k.c_str(), v.c_str()); fflush(stdout); }
static void sync(const char* name) { printf("SYNC %s\n", name); fflush(stdout); std::string l; std::getline(std::cin, l); }

static Sql_t* newHandle()
{
    Sql_t* h = Sql_MallocManaged();
    if (h && Sql_Connect(h, g_user, g_pw, "127.0.0.1", (uint16)g_port, g_db) != SQL_SUCCESS) { Sql_Free(h); return nullptr; }
    return h;
}

static const char* outcomeName(Outcome o)
{
    switch (o) { case Outcome::Committed: return "Committed"; case Outcome::AlreadyCancelled: return "AlreadyCancelled";
                 case Outcome::NoChange: return "NoChange"; case Outcome::Unknown: return "Unknown"; default: return "Inconsistent"; }
}
static const char* reasonName(Reason r)
{
    switch (r) {
    case Reason::None: return "None"; case Reason::NotFound: return "NotFound"; case Reason::WrongSeller: return "WrongSeller";
    case Reason::Sold: return "Sold"; case Reason::TupleMismatch: return "TupleMismatch"; case Reason::IdentityConflict: return "IdentityConflict";
    case Reason::RowCountMismatch: return "RowCountMismatch"; case Reason::StatementFailed: return "StatementFailed";
    case Reason::TransactionUnavailable: return "TransactionUnavailable"; case Reason::NotCommitted: return "NotCommitted";
    case Reason::PriorOutcomeUnresolved: return "PriorOutcomeUnresolved"; case Reason::PriorInconsistent: return "PriorInconsistent";
    case Reason::ReconcileBlocked: return "ReconcileBlocked"; case Reason::SchemaNotAdmitted: return "SchemaNotAdmitted";
    default: return "RequestMismatch"; }
}
static void show(const std::string& tag, const Result& r, const Repository& repo, uint32 id)
{
    fact(tag + ".outcome", outcomeName(r.outcome));
    fact(tag + ".reason", reasonName(r.reason));
    fact(tag + ".reconciled", r.reconciled ? "true" : "false");
    fact(tag + ".unresolved", repo.unresolved(id) ? "true" : "false");
}

// Seed tuples (must match ah_cancel_live.py): id -> seller, item, stack, price.
static Request reqFor(uint32 id)
{
    switch (id)
    {
    case 100: case 101: return { id, 1, 4096, 0, 5000 };
    case 102: return { id, 2, 8192, 1, 777 };
    case 104: return { id, 3, 9001, 0, 300 };
    case 105: return { id, 3, 9002, 0, 400 };
    default:  return { id, 1, 1, 0, 1 };
    }
}

int main(int argc, char** argv)
{
    if (argc < 6) return 2;
    const std::string sc = argv[1];
    g_port = (unsigned)atoi(argv[2]); g_user = argv[3]; g_pw = argv[4]; g_db = argv[5];
    const uint32 id = argc > 6 ? (uint32)atoi(argv[6]) : 100;
    const std::string variant = argc > 7 ? argv[7] : "";

    Repository repo(newHandle);
    if (sc == "admit")
    {
        const AdmissionResult a = repo.admitSchema();
        fact("admit.ok", a.ok ? "true" : "false");
        fact("admit.detail", a.detail);
    }
    else if (sc == "cancel")
    {
        show("cancel", repo.cancel(reqFor(id)), repo, id);
    }
    else if (sc == "cancel2") // same repository, same request, twice
    {
        show("first", repo.cancel(reqFor(id)), repo, id);
        show("second", repo.cancel(reqFor(id)), repo, id);
    }
    else if (sc == "bad_schema") // run against the deliberately unsuitable database
    {
        const AdmissionResult a = repo.admitSchema();
        fact("admit.ok", a.ok ? "true" : "false");
        fact("admit.detail", a.detail);
        show("cancel", repo.cancel(reqFor(id)), repo, id);
        show("reconcile", repo.reconcile(reqFor(id)), repo, id);
    }
    else if (sc == "orphan") // old session still in flight; then a recreated repository
    {
        show("a_cancel", repo.cancel(reqFor(id)), repo, id);
        sync("ORPHANED");
        Repository recreated(newHandle);
        show("b_reconcile", recreated.reconcile(reqFor(id)), recreated, id);
        show("b_cancel", recreated.cancel(reqFor(id)), recreated, id);
        sync("RELEASED");
        show("b_reconcile2", recreated.reconcile(reqFor(id)), recreated, id);
        show("b_cancel2", recreated.cancel(reqFor(id)), recreated, id);
    }
    else
        return 2;
    fact("done", "1");
    return 0;
}
