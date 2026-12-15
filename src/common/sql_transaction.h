#ifndef _COMMON_SQL_TRANSACTION_H
#define _COMMON_SQL_TRANSACTION_H

#include <atomic>
#include <cstdint>

// State of one managed SQL handle. Tokens are capabilities: zero is never
// issued, and each is bound to one handle and one connection generation.
// There is deliberately no transition out of Quarantined.
class SqlManagedTransactionState
{
public:
    enum class Phase
    {
        Disconnected,
        Ready,
        Active,
        Quarantined
    };

    struct Owner
    {
        uint64_t token = 0;
        uint64_t generation = 0;
        const void* handle = nullptr;

        bool valid() const
        {
            return token != 0 && generation != 0;
        }
    };

    Phase phase() const
    {
        return m_phase;
    }

    uint64_t generation() const
    {
        return m_generation;
    }

    bool connected(uint64_t generation)
    {
        // Only a never-connected object is admitted.
        if (m_phase != Phase::Disconnected || generation == 0)
            return false;
        m_generation = generation;
        m_phase = Phase::Ready;
        return true;
    }

    bool acquire(Owner& owner)
    {
        if (m_phase != Phase::Ready || m_owner.token != 0)
            return false;
        m_owner.token = nextToken();
        m_owner.generation = m_generation;
        m_owner.handle = this;
        owner = m_owner;
        return true;
    }

    bool validate(const Owner& owner) const
    {
        return m_phase == Phase::Active && matches(owner);
    }

    bool validateAcquired(const Owner& owner) const
    {
        return m_phase == Phase::Ready && matches(owner);
    }

    bool begin(const Owner& owner)
    {
        if (!validateAcquired(owner))
            return false;
        m_phase = Phase::Active;
        return true;
    }

    bool release(const Owner& owner)
    {
        if (!validate(owner))
            return false;
        invalidateOwner();
        m_phase = Phase::Ready;
        return true;
    }

    bool releaseBeforeBegin(const Owner& owner)
    {
        if (!validateAcquired(owner))
            return false;
        invalidateOwner();
        return true;
    }

    void quarantine()
    {
        invalidateOwner();
        m_phase = Phase::Quarantined;
    }

    bool owned() const
    {
        return m_owner.token != 0;
    }

private:
    bool matches(const Owner& owner) const
    {
        return owner.valid() && owner.handle == this &&
            owner.token == m_owner.token &&
            owner.generation == m_owner.generation &&
            owner.generation == m_generation;
    }

    static uint64_t nextToken()
    {
        static std::atomic<uint64_t> token{ 0 };
        uint64_t next = ++token;
        if (next == 0)
            next = ++token;
        return next;
    }

    void invalidateOwner()
    {
        m_owner = Owner{};
    }

    Phase m_phase = Phase::Disconnected;
    uint64_t m_generation = 0;
    Owner m_owner{};
};

#endif
