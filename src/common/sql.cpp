/*
===========================================================================

  Copyright (c) 2010-2015 Darkstar Dev Teams

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see http://www.gnu.org/licenses/

  This file is part of DarkStar-server source code.

===========================================================================
*/

#include "../common/showmsg.h"
#include "../common/timer.h"
#include "../common/taskmgr.h"

#include "sql.h"
#include <string.h>
#include <stdlib.h>
#include <cstdio>
#include <cctype>
#include <atomic>

static std::atomic<uint64_t> g_sqlConnectionGeneration{ 0 };

static uint64_t Sql_NextConnectionGeneration()
{
    uint64_t generation = ++g_sqlConnectionGeneration;
    if (generation == 0)
        generation = ++g_sqlConnectionGeneration;
    return generation;
}

// Frees the stored result without an ownership check. Internal use only.
static void Sql_ReleaseResult(Sql_t* self)
{
    if (self->result)
    {
        mysql_free_result(self->result);
        self->result  = NULL;
        self->row     = NULL;
        self->lengths = NULL;
    }
}

static void Sql_Quarantine(Sql_t* self)
{
    Sql_ReleaseResult(self);
    self->transaction.quarantine();
}

/************************************************************************
*																		*
*  Column length receiver.												*
*  Takes care of the possible size missmatch between uint32 and			*
*  unsigned long.				  										*
*																		*
************************************************************************/

struct s_column_length
{
	uint32* out_length;
	uint32  length;
};

/************************************************************************
*																		*
*  Allocates and initializes a new Sql handle.							*
*																		*
************************************************************************/

Sql_t* Sql_Malloc(void)
{
	Sql_t* self;

    self = new Sql_t{};
	mysql_init(&self->handle);
	self->conn = &self->handle;
	self->lengths = NULL;
	self->result  = NULL;
	self->keepalive = CTaskMgr::TASK_INVALID;
	self->managed = false;
	self->connectionGeneration = 0;
	self->managedThreadId = 0;
	return self;
}

Sql_t* Sql_MallocManaged(void)
{
    // The connector allocates and sizes its own MYSQL object; the vendored
    // header does not describe the DLL's layout. mysql_close frees it.
    MYSQL* conn = mysql_init(nullptr);
    if (!conn)
    {
        ShowSQL("mysql_init failed for a managed handle\n");
        return nullptr;
    }
    Sql_t* self = new Sql_t{};
    self->conn = conn;
    self->keepalive = CTaskMgr::TASK_INVALID;
    self->managed = true;
    return self;
}

/************************************************************************
*																		*
*  Establishes a connection.											*
*																		*
************************************************************************/

int32 Sql_Connect(Sql_t* self, const char* user, const char* passwd, const char* host, uint16 port, const char* db)
{
	if( self == NULL )
		return SQL_ERROR;

	if (self->managed)
	{
		// A managed handle is connected once. Never re-run connect on a live,
		// owned or quarantined handle.
		if (self->transaction.phase() != SqlManagedTransactionState::Phase::Disconnected)
			return SQL_ERROR;

		// Verified against the shipped libmariadb64.dll by
		// tools/tests/sql_connector_probe.py. Do not write MYSQL::reconnect: the
		// vendored header's struct layout does not match the DLL.
		my_bool reconnect = 0;
		if (mysql_options(self->conn, MYSQL_OPT_RECONNECT, &reconnect) != 0)
			return SQL_ERROR;
	}

    self->buf.clear();
	if( !mysql_real_connect(self->conn, host, user, passwd, db, (uint32)port, NULL/*unix_socket*/, 0/*clientflag*/) )
	{
		ShowSQL("%s\n", mysql_error(self->conn));
		return SQL_ERROR;
	}

	if (self->managed)
	{
		self->connectionGeneration = Sql_NextConnectionGeneration();
		self->managedThreadId = mysql_thread_id(self->conn);
		if (self->managedThreadId == 0 || !self->transaction.connected(self->connectionGeneration))
		{
			Sql_Quarantine(self);
			return SQL_ERROR;
		}
	}

	return SQL_SUCCESS;
}

/************************************************************************
*																		*
*  Retrieves the timeout of the connection.								*
*																		*
************************************************************************/

int32 Sql_GetTimeout(Sql_t* self, uint32* out_timeout)
{
	if( self && out_timeout && SQL_SUCCESS == Sql_Query(self, "SHOW VARIABLES LIKE 'wait_timeout'") )
	{
		char* data;
		size_t len;
		if( SQL_SUCCESS == Sql_NextRow(self) &&
			SQL_SUCCESS == Sql_GetData(self, 1, &data, &len) )
		{
			*out_timeout = (uint32)strtoul(data, NULL, 10);
			Sql_FreeResult(self);
			return SQL_SUCCESS;
		}
		Sql_FreeResult(self);
	}
	return SQL_ERROR;
}

/************************************************************************
*																		*
*  Retrieves the name of the columns of a table into out_buf, with		*
*  the separator after each name.										*
*																		*
************************************************************************/

int32 Sql_GetColumnNames(Sql_t* self, const char* table, char* out_buf, size_t buf_len, char sep)
{
	char* data;
	size_t len;
	size_t off = 0;

	if( self == NULL || SQL_ERROR == Sql_Query(self, "EXPLAIN `%s`", table) )
		return SQL_ERROR;

	out_buf[off] = '\0';
	while( SQL_SUCCESS == Sql_NextRow(self) && SQL_SUCCESS == Sql_GetData(self, 0, &data, &len) )
	{
		len = strnlen(data, len);
		if( off + len + 2 > buf_len )
		{
			ShowDebug("Sql_GetColumns: output buffer is too small\n");
			*out_buf = '\0';
			return SQL_ERROR;
		}
		memcpy(out_buf+off, data, len);
		off += len;
		out_buf[off++] = sep;
	}
	out_buf[off] = '\0';
	Sql_FreeResult(self);
	return SQL_SUCCESS;
}

/************************************************************************
*																		*
*  Changes the encoding of the connection.								*
*																		*
************************************************************************/

int32 Sql_SetEncoding(Sql_t* self, const char* encoding)
{
	if (self && self->managed)
		return SQL_ERROR;
	if( self && mysql_set_character_set(self->conn, encoding) == 0 )
	{
		return SQL_SUCCESS;
	}
	return SQL_ERROR;
}

/************************************************************************
*																		*
*  Pings the connection.												*
*																		*
************************************************************************/

int32 Sql_Ping(Sql_t* self)
{
	if (self && self->managed)
		return SQL_ERROR;
	if( self && mysql_ping(self->conn) == 0 )
	{
		return SQL_SUCCESS;
	}
	return SQL_ERROR;
}

/************************************************************************
*																		*
*  Wrapper function for Sql_Ping.										*
*																		*
************************************************************************/

// @private

static int32 Sql_P_KeepaliveTimer(time_point tick,CTaskMgr::CTask* PTask)
{
	Sql_t* self = (Sql_t*)PTask->m_data;
	ShowInfo("Pinging SQL server to keep connection alive...\n");
	Sql_Ping(self);
	return 0;
}

/************************************************************************
*																		*
*  Establishes keepalive (periodic ping) on the connection				*
*																		*
************************************************************************/

/// @return the keepalive timer id, or INVALID_TIMER

int32 Sql_Keepalive(Sql_t* self)
{
	if (self && self->managed)
		return SQL_ERROR;
	uint32 timeout, ping_interval;

	// set a default value first
	timeout = 28800; // 8 hours

	// request the timeout value from the mysql server
	Sql_GetTimeout(self, &timeout);

	if( timeout < 60 )
	{
		timeout = 60;
	}
	// establish keepalive
	ping_interval = timeout - 30; // 30-second reserve
	CTaskMgr::getInstance()->AddTask("Sql_P_KeepAliveTimer",server_clock::now()+std::chrono::seconds(ping_interval),self,CTaskMgr::TASK_INTERVAL,Sql_P_KeepaliveTimer,std::chrono::seconds(ping_interval));
	return 0;
}

/************************************************************************
*																		*
*  Escapes a string.													*
*																		*
************************************************************************/

size_t Sql_EscapeStringLen(Sql_t* self, char *out_to, const char *from, size_t from_len)
{
	if (self && self->managed)
	{
		// Managed handles escape through Sql_ManagedEscapeStringLen.
		out_to[0] = '\0';
		return 0;
	}
	if( self )
		return (size_t)mysql_real_escape_string(self->conn, out_to, from, (uint32)from_len);
	else
		return (size_t)mysql_escape_string(out_to, from, (uint32)from_len);
}

/************************************************************************
*																		*
*  Escapes a string.													*
*																		*
************************************************************************/

size_t Sql_EscapeString(Sql_t* self, char *out_to, const char *from)
{
	return Sql_EscapeStringLen(self,out_to,from,strlen(from));
}

/************************************************************************
*																		*
*  Executes a query.													*
*																		*
************************************************************************/

static int32 Sql_ExecStr(Sql_t* self, const char* query)
{
	Sql_ReleaseResult(self);
    self->buf.clear();
	self->buf += query;
	if( mysql_real_query(self->conn, self->buf.c_str(), self->buf.length()) )
	{
		// 2026-09-14, temporary diagnostic: print the actual failing query text alongside
		// MariaDB's own truncated "near '...'" fragment, to pin down which query is malformed
		// instead of guessing from the fragment alone. Safe to remove once root-caused.
		ShowSQL("DB error - %s\n", mysql_error(self->conn));
		ShowSQL("DB error query text - %s\n", self->buf.c_str());
		return SQL_ERROR;
	}
	self->result = mysql_store_result(self->conn);
	if( mysql_errno(self->conn) != 0 )
	{
		ShowSQL("DB error - %s\n", mysql_error(self->conn));
		ShowSQL("DB error query text - %s\n", self->buf.c_str());
		return SQL_ERROR;
	}
	return SQL_SUCCESS;
}

int32 Sql_QueryStr(Sql_t* self, const char* query)
{
	if( self == NULL || self->managed )
		return SQL_ERROR;
	return Sql_ExecStr(self, query);
}

/************************************************************************
*																		*
*				  														*
*																		*
************************************************************************/

uint64 Sql_AffectedRows(Sql_t* self)
{
	if (self && self->managed) return 0;
	if( self )
	{
		return (uint64)mysql_affected_rows(self->conn);
	}
	return 0;
}

/************************************************************************
*																		*
*  Returns the number of the AUTO_INCREMENT column of the last			*
*  INSERT/UPDATE query.				  									*
*																		*
************************************************************************/

uint64 Sql_LastInsertId(Sql_t* self)
{
	if (self && self->managed) return 0;
	if( self )
	{
		return (uint64)mysql_insert_id(self->conn);
	}
	return 0;
}

/************************************************************************
*																		*
*  Returns the number of columns in each row of the result.				*
*																		*
************************************************************************/

uint32 Sql_NumColumns(Sql_t* self)
{
	if (self && self->managed) return 0;
	if( self && self->result )
	{
		return (uint32)mysql_num_fields(self->result);
	}
	return 0;
}

/************************************************************************
*																		*
*  Returns the number of rows in the result.							*
*																		*
************************************************************************/

uint64 Sql_NumRows(Sql_t* self)
{
	if (self && self->managed) return 0;
	if( self && self->result )
	{
		return (uint64)mysql_num_rows(self->result);
	}
	return 0;
}

/************************************************************************
*																		*
*  Fetches the next row.												*
*																		*
************************************************************************/

int32 Sql_NextRow(Sql_t* self)
{
	if (self && self->managed) return SQL_ERROR;
	if( self && self->result )
	{
		self->row = mysql_fetch_row(self->result);
		if( self->row )
		{
			self->lengths = mysql_fetch_lengths(self->result);
			return SQL_SUCCESS;
		}
		self->lengths = NULL;
		if( mysql_errno(self->conn) == 0 )
		{
			return SQL_NO_DATA;
		}
	}
	ShowFatalError("Sql_NextRow: SQL_ERROR\n");
	return SQL_ERROR;
}

/************************************************************************
*																		*
*  Gets the data of a column.											*
*																		*
************************************************************************/

int32 Sql_GetData(Sql_t* self, size_t col, char** out_buf, size_t* out_len)
{
	if (self && self->managed) return SQL_ERROR;
	if( self && self->row )
	{
		if( col < Sql_NumColumns(self) )
		{
			if( out_buf ) *out_buf = self->row[col];
			if( out_len ) *out_len = (size_t)self->lengths[col];
		}
		else // out of range - ignore
		{
			if( out_buf ) *out_buf = NULL;
			if( out_len ) *out_len = 0;
		}
		return SQL_SUCCESS;
	}
	ShowFatalError("Sql_GetData: SQL_ERROR\n");
	return SQL_ERROR;
}

/************************************************************************
*																		*
*				  														*
*																		*
************************************************************************/

int8* Sql_GetData(Sql_t* self, size_t col)
{
	if (self && self->managed) return NULL;
	if( self && self->row )
	{
		if( col < Sql_NumColumns(self) )
		{
			return self->row[col];
		}
	}
	ShowFatalError("Sql_GetData: SQL_ERROR\n");
	return NULL;
}

/************************************************************************
*																		*
*				  														*
*																		*
************************************************************************/

int32 Sql_GetIntData(Sql_t *self, size_t col)
{
	if (self && self->managed) return 0;
	if( self && self->row )
	{
		if( col < Sql_NumColumns(self) )
		{
			return (self->row[col] ? (int32)atoi(self->row[col]) : 0);
		}
	}
	ShowFatalError("Sql_GetIntData: SQL_ERROR\n");
	return 0;
}

/************************************************************************
*																		*
*				  														*
*																		*
************************************************************************/

uint32 Sql_GetUIntData(Sql_t *self, size_t col)
{
	if (self && self->managed) return 0;
	if( self && self->row )
	{
		if( col < Sql_NumColumns(self) )
		{
			return (self->row[col] ? (uint32)strtoul(self->row[col],NULL,10) : 0);
		}
	}
	ShowFatalError("Sql_GetUIntData: SQL_ERROR\n");
	return 0;
}

/************************************************************************
*																		*
*				  														*
*																		*
************************************************************************/

float Sql_GetFloatData(Sql_t *self, size_t col)
{
	if (self && self->managed) return 0;
	if( self && self->row )
	{
		if( col < Sql_NumColumns(self) )
		{
			return (self->row[col] ? (float)atof(self->row[col]) : 0.f);
		}
	}
	ShowFatalError("Sql_GetFloatData: SQL_ERROR\n");
	return 0;
}

/************************************************************************
*																		*
*  Frees the result of the query.										*
*																		*
************************************************************************/

void Sql_FreeResult(Sql_t* self)
{
	if( self && !self->managed )
	{
		Sql_ReleaseResult(self);
	}
}

/************************************************************************
*																		*
*  Shows debug information (last query).								*
*																		*
************************************************************************/

void Sql_ShowDebug_(Sql_t* self, const char* debug_file, const unsigned long debug_line)
{
	if( self->buf.length() > 0 )
	{
		ShowDebug("at %s:%lu - %s\n", debug_file, debug_line, self->buf.c_str());
	}
	else
	{
		ShowDebug("at %s:%lu\n", debug_file, debug_line);
	}
}

/************************************************************************
*																		*
*  Frees a Sql handle returned by Sql_Malloc.							*
*																		*
************************************************************************/

void Sql_Free(Sql_t* self) 
{
	if( self )
	{
		if (self->managed)
		{
			if (self->transaction.owned())
			{
				ShowSQL("Sql_Free refused: managed handle is owned (use Sql_ManagedDiscard)\n");
				return;
			}
			Sql_ReleaseResult(self);
		}
        mysql_close(self->conn);
		Sql_FreeResult(self);
		if( self->keepalive != CTaskMgr::TASK_INVALID ) CTaskMgr::getInstance()->RemoveTask("Sql_P_KeepAliveTimer");
		delete self;
	}
}

bool Sql_SetAutoCommit(Sql_t* self, bool value)
{
    if (self && self->managed) return false;
    uint8 val = (value) ? 1 : 0;

    //if( self && mysql_autocommit(self->conn, val) == 0)
    if( self && Sql_Query(self, "SET @@autocommit = %u", val) != SQL_ERROR)
    {
        return true;
    }

    ShowFatalError("Sql_SetAutoCommit: SQL_ERROR\n");
    return false;
}

bool Sql_TryGetAutoCommit(Sql_t* self, bool* enabled)
{
    if (self && self->managed) return false;
    if (!self || !enabled || Sql_Query(self, "SELECT @@autocommit;") == SQL_ERROR ||
        Sql_NumRows(self) != 1 || Sql_NextRow(self) != SQL_SUCCESS)
    {
        return false;
    }

    char* value = nullptr;
    size_t length = 0;
    if (Sql_GetData(self, 0, &value, &length) != SQL_SUCCESS || !value ||
        length != 1 || (value[0] != '0' && value[0] != '1'))
    {
        return false;
    }
    *enabled = value[0] == '1';
    return true;
}

bool Sql_GetAutoCommit(Sql_t* self)
{
    bool enabled = false;
    if (Sql_TryGetAutoCommit(self, &enabled))
    {
        return enabled;
    }

    ShowFatalError("Sql_GetAutoCommit: SQL_ERROR\n");
    return false;
}

bool Sql_TransactionStart(Sql_t* self)
{
    if (self && self->managed) return false;
    if( self && Sql_Query(self, "START TRANSACTION;") != SQL_ERROR)
    {
        return true;
    }

    ShowFatalError("Sql_TransactionStart: SQL_ERROR\n");
    return false;
}

bool Sql_TransactionCommit(Sql_t* self)
{
    if (self && self->managed) return false;
    if( self && mysql_commit(self->conn) == 0)
    {
        return true;
    }

    ShowFatalError("Sql_TransactionCommit: SQL_ERROR\n");
    return false;
}

bool Sql_TransactionRollback(Sql_t* self)
{
    if (self && self->managed) return false;
    //if( self && mysql_rollback(self->conn) == 0)
    if( self && Sql_Query(self, "ROLLBACK;") != SQL_ERROR)
    {
        return true;
    }

    ShowFatalError("Sql_TransactionRollback: SQL_ERROR\n");
    return false;
}

/************************************************************************
*																		*
*  Managed (opt-in) transactions. Every operation after connect needs	*
*  the owner capability; a refused call reaches no native driver entry.	*
*																		*
************************************************************************/

static bool Sql_Owns(Sql_t* self, const SqlManagedTransactionState::Owner& owner)
{
    return self && self->managed &&
        (self->transaction.validate(owner) || self->transaction.validateAcquired(owner));
}

static bool Sql_IsActiveOwner(Sql_t* self, const SqlManagedTransactionState::Owner& owner)
{
    return self && self->managed && self->transaction.validate(owner);
}

static bool Sql_SameConnection(Sql_t* self)
{
    return mysql_thread_id(self->conn) == self->managedThreadId;
}

bool Sql_ManagedAcquire(Sql_t* self, SqlManagedTransactionState::Owner* owner)
{
    return self && self->managed && owner && self->transaction.acquire(*owner);
}

bool Sql_ManagedIsQuarantined(const Sql_t* self)
{
    return self && self->managed && self->transaction.phase() == SqlManagedTransactionState::Phase::Quarantined;
}

bool Sql_ManagedBegin(Sql_t* self, const SqlManagedTransactionState::Owner& owner)
{
    if (!self || !self->managed || !self->transaction.validateAcquired(owner))
        return false;

    // Admission requires the original connection with autocommit known to be on.
    // Anything else is an unexplained session state: quarantine it.
    bool autoCommit = false;
    if (Sql_SameConnection(self) && Sql_ExecStr(self, "SELECT @@autocommit;") != SQL_ERROR &&
        self->result && mysql_num_rows(self->result) == 1)
    {
        MYSQL_ROW row = mysql_fetch_row(self->result);
        unsigned long* lengths = row ? mysql_fetch_lengths(self->result) : NULL;
        autoCommit = row && lengths && row[0] && lengths[0] == 1 && row[0][0] == '1';
    }
    Sql_ReleaseResult(self);
    // Revalidate identity immediately before START TRANSACTION.
    if (!autoCommit || !Sql_SameConnection(self) ||
        Sql_ExecStr(self, "START TRANSACTION;") == SQL_ERROR || !Sql_SameConnection(self))
    {
        Sql_Quarantine(self);
        return false;
    }
    Sql_ReleaseResult(self);
    return self->transaction.begin(owner);
}

// Allow-list of the leading keyword. This is not a SQL parser; see the slice README.
static bool Sql_ManagedStatementAllowed(const char* query)
{
    while (*query == ' ' || *query == '\t' || *query == '\r' || *query == '\n')
        ++query;
    std::string word;
    while (isalpha((unsigned char)*query))
        word += (char)toupper((unsigned char)*query++);
    return word == "SELECT" || word == "INSERT" || word == "UPDATE" || word == "DELETE" || word == "REPLACE";
}

int32 Sql_ManagedQueryStr(Sql_t* self, const SqlManagedTransactionState::Owner& owner, const char* query)
{
    if (!Sql_IsActiveOwner(self, owner) || !query || !Sql_ManagedStatementAllowed(query))
        return SQL_ERROR;

    if (!Sql_SameConnection(self) || Sql_ExecStr(self, query) == SQL_ERROR || !Sql_SameConnection(self))
    {
        Sql_Quarantine(self);
        return SQL_ERROR;
    }
    return SQL_SUCCESS;
}

bool Sql_ManagedEscapeStringLen(Sql_t* self, const SqlManagedTransactionState::Owner& owner,
    char* out_to, const char* from, size_t from_len, size_t* out_len)
{
    if (!Sql_Owns(self, owner) || !out_to || !from)
        return false;
    const size_t length = (size_t)mysql_real_escape_string(self->conn, out_to, from, (uint32)from_len);
    if (out_len)
        *out_len = length;
    return true;
}

bool Sql_ManagedAffectedRows(Sql_t* self, const SqlManagedTransactionState::Owner& owner, uint64* out_rows)
{
    if (!Sql_IsActiveOwner(self, owner) || !out_rows)
        return false;
    *out_rows = (uint64)mysql_affected_rows(self->conn);
    return true;
}

bool Sql_ManagedLastInsertId(Sql_t* self, const SqlManagedTransactionState::Owner& owner, uint64* out_id)
{
    if (!Sql_IsActiveOwner(self, owner) || !out_id)
        return false;
    *out_id = (uint64)mysql_insert_id(self->conn);
    return true;
}

bool Sql_ManagedNumRows(Sql_t* self, const SqlManagedTransactionState::Owner& owner, uint64* out_rows)
{
    if (!Sql_IsActiveOwner(self, owner) || !self->result || !out_rows)
        return false;
    *out_rows = (uint64)mysql_num_rows(self->result);
    return true;
}

bool Sql_ManagedNumColumns(Sql_t* self, const SqlManagedTransactionState::Owner& owner, uint32* out_columns)
{
    if (!Sql_IsActiveOwner(self, owner) || !self->result || !out_columns)
        return false;
    *out_columns = (uint32)mysql_num_fields(self->result);
    return true;
}

int32 Sql_ManagedNextRow(Sql_t* self, const SqlManagedTransactionState::Owner& owner)
{
    if (!Sql_IsActiveOwner(self, owner) || !self->result)
        return SQL_ERROR;
    self->row = mysql_fetch_row(self->result);
    if (self->row)
    {
        self->lengths = mysql_fetch_lengths(self->result);
        return SQL_SUCCESS;
    }
    self->lengths = NULL;
    // A stored (fully buffered) result: a null row is the end of the set.
    return SQL_NO_DATA;
}

bool Sql_ManagedGetData(Sql_t* self, const SqlManagedTransactionState::Owner& owner,
    size_t col, char** out_buf, size_t* out_len)
{
    if (!Sql_IsActiveOwner(self, owner) || !self->result || !self->row || !out_buf ||
        col >= (size_t)mysql_num_fields(self->result))
        return false;
    *out_buf = self->row[col];
    if (out_len)
        *out_len = (size_t)self->lengths[col];
    return true;
}

bool Sql_ManagedFreeResult(Sql_t* self, const SqlManagedTransactionState::Owner& owner)
{
    if (!Sql_IsActiveOwner(self, owner))
        return false;
    Sql_ReleaseResult(self);
    return true;
}

SqlCommitResult Sql_ManagedCommit(Sql_t* self, const SqlManagedTransactionState::Owner& owner)
{
    if (!Sql_IsActiveOwner(self, owner))
        return SqlCommitResult::NotAttempted;
    Sql_ReleaseResult(self);
    // Once the owner asks to commit, any failure leaves the outcome unknown to
    // this layer. It is never retried or replayed here.
    if (!Sql_SameConnection(self) || mysql_commit(self->conn) != 0 || !Sql_SameConnection(self))
    {
        Sql_Quarantine(self);
        return SqlCommitResult::Unknown;
    }
    self->transaction.release(owner);
    return SqlCommitResult::Committed;
}

bool Sql_ManagedRollback(Sql_t* self, const SqlManagedTransactionState::Owner& owner)
{
    if (!Sql_IsActiveOwner(self, owner))
        return false;
    Sql_ReleaseResult(self);
    if (!Sql_SameConnection(self) || mysql_rollback(self->conn) != 0 || !Sql_SameConnection(self))
    {
        Sql_Quarantine(self);
        return false;
    }
    return self->transaction.release(owner);
}

bool Sql_ManagedRelease(Sql_t* self, const SqlManagedTransactionState::Owner& owner)
{
    return self && self->managed && self->transaction.releaseBeforeBegin(owner);
}

bool Sql_ManagedDiscard(Sql_t* self, const SqlManagedTransactionState::Owner& owner)
{
    if (!Sql_Owns(self, owner))
        return false;
    // Closing the connection makes the server roll back anything uncommitted.
    Sql_Quarantine(self);
    Sql_Free(self);
    return true;
}
