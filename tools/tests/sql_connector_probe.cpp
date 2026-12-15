// Runtime probe of the linked MariaDB client's reconnect behaviour.
// Talks only to the loopback fake server in sql_connector_probe.py.
#include <winsock2.h>
#include <mysql/mysql.h>

#include <cstdio>
#include <cstdlib>
#include <cstring>

int main(int argc, char** argv)
{
    if (argc != 5) return 2;
    const unsigned int port = (unsigned int)atoi(argv[1]);
    const my_bool wanted = (my_bool)atoi(argv[2]);
    const bool usePing = strcmp(argv[3], "ping") == 0;
    const unsigned long clientFlags = strtoul(argv[4], NULL, 10);

    // Connector-owned allocation, as managed handles use.
    MYSQL* db = mysql_init(NULL);
    if (!db) return 5;
    if (mysql_options(db, MYSQL_OPT_RECONNECT, &wanted) != 0) return 3;
    printf("client_version=%lu\n", mysql_get_client_version());
    if (!mysql_real_connect(db, "127.0.0.1", "probe", "", "probe", port, NULL, clientFlags))
    {
        printf("connect_error=%s\n", mysql_error(db));
        return 4;
    }
    printf("thread_id_first=%lu\n", mysql_thread_id(db));

    // The server answers this query, then drops the socket.
    const char* drop = "DROP_AFTER_REPLY";
    printf("first_query=%s\n", mysql_real_query(db, drop, (unsigned long)strlen(drop)) == 0 ? "ok" : "failed");
    Sleep(200);

    for (int i = 0; i < 2; ++i)
    {
        const int rc = usePing ? mysql_ping(db) : mysql_real_query(db, "DO 1", 4);
        printf("after_drop_%d=%s\n", i, rc == 0 ? "ok" : "failed");
    }
    printf("thread_id_last=%lu\n", mysql_thread_id(db));
    mysql_close(db);
    return 0;
}
