#include "racingpayloadcrypto.h"

#include <algorithm>
#include <cstdint>
#include <cstring>
#include <vector>

// Windows signs with CNG; every other platform (and the Windows test with RACING_PORTABLE_HMAC) uses the
// self-contained SHA-256 below. Both produce the same HMAC-SHA256, so persisted signatures are interchangeable.
#if defined(_WIN32) && !defined(RACING_PORTABLE_HMAC)
#define RACING_USE_CNG 1
#include <windows.h>
#include <bcrypt.h>
#endif

namespace racingpayloadcrypto
{
    void Wipe(void* data, size_t length)
    {
        volatile unsigned char* bytes = static_cast<volatile unsigned char*>(data);
        while (length--)
        {
            *bytes++ = 0;
        }
    }

#ifndef RACING_USE_CNG
    namespace
    {
        struct Sha256
        {
            std::uint32_t h[8];
            unsigned char block[64];
            std::uint64_t total;
            size_t fill;
        };

        const std::uint32_t K[64] = {
            0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
            0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
            0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
            0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
            0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
            0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
            0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
            0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2};

        std::uint32_t rotr(std::uint32_t x, unsigned n) { return (x >> n) | (x << (32 - n)); }

        void compress(Sha256& s, const unsigned char* in)
        {
            std::uint32_t w[64];
            for (int i = 0; i < 16; ++i)
            {
                w[i] = (std::uint32_t(in[i * 4]) << 24) | (std::uint32_t(in[i * 4 + 1]) << 16) |
                       (std::uint32_t(in[i * 4 + 2]) << 8) | std::uint32_t(in[i * 4 + 3]);
            }
            for (int i = 16; i < 64; ++i)
            {
                const std::uint32_t s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
                const std::uint32_t s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
                w[i] = w[i - 16] + s0 + w[i - 7] + s1;
            }
            std::uint32_t a = s.h[0], b = s.h[1], c = s.h[2], d = s.h[3], e = s.h[4], f = s.h[5], g = s.h[6], hh = s.h[7];
            for (int i = 0; i < 64; ++i)
            {
                const std::uint32_t t1 = hh + (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) + ((e & f) ^ (~e & g)) + K[i] + w[i];
                const std::uint32_t t2 = (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
                hh = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
            }
            s.h[0] += a; s.h[1] += b; s.h[2] += c; s.h[3] += d; s.h[4] += e; s.h[5] += f; s.h[6] += g; s.h[7] += hh;
        }

        void begin(Sha256& s)
        {
            static const std::uint32_t init[8] = {0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
                                                  0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19};
            std::memcpy(s.h, init, sizeof(init));
            s.total = 0;
            s.fill = 0;
        }

        void update(Sha256& s, const unsigned char* data, size_t length)
        {
            s.total += length;
            while (length)
            {
                const size_t take = std::min<size_t>(64 - s.fill, length);
                std::memcpy(s.block + s.fill, data, take);
                s.fill += take;
                data += take;
                length -= take;
                if (s.fill == 64)
                {
                    compress(s, s.block);
                    s.fill = 0;
                }
            }
        }

        void finish(Sha256& s, unsigned char out[32])
        {
            const std::uint64_t bits = s.total * 8;
            const unsigned char pad = 0x80;
            update(s, &pad, 1);
            const unsigned char zero = 0;
            while (s.fill != 56)
            {
                update(s, &zero, 1);
            }
            unsigned char length[8];
            for (int i = 0; i < 8; ++i)
            {
                length[i] = static_cast<unsigned char>(bits >> (56 - 8 * i));
            }
            update(s, length, 8);
            for (int i = 0; i < 8; ++i)
            {
                out[i * 4] = static_cast<unsigned char>(s.h[i] >> 24);
                out[i * 4 + 1] = static_cast<unsigned char>(s.h[i] >> 16);
                out[i * 4 + 2] = static_cast<unsigned char>(s.h[i] >> 8);
                out[i * 4 + 3] = static_cast<unsigned char>(s.h[i]);
            }
        }

        void hmac(const unsigned char* key, size_t keyLength, const unsigned char* message, size_t length, unsigned char out[32])
        {
            unsigned char k[64] = {};
            if (keyLength > 64)
            {
                Sha256 s;
                begin(s);
                update(s, key, keyLength);
                finish(s, k);
            }
            else
            {
                std::memcpy(k, key, keyLength);
            }
            unsigned char pad[64], inner[32];
            for (int i = 0; i < 64; ++i) pad[i] = k[i] ^ 0x36;
            Sha256 s;
            begin(s);
            update(s, pad, 64);
            update(s, message, length);
            finish(s, inner);
            for (int i = 0; i < 64; ++i) pad[i] = k[i] ^ 0x5c;
            begin(s);
            update(s, pad, 64);
            update(s, inner, 32);
            finish(s, out);
            Wipe(k, sizeof(k));
            Wipe(pad, sizeof(pad));
            Wipe(inner, sizeof(inner));
            Wipe(&s, sizeof(s));
        }
    }
#endif

    bool SignPayload(const char* key, size_t keyLength, const char* payload, size_t payloadLength,
                     unsigned char signature[32])
    {
        static const char domain[] = "offline-circuit-record-v1";
        constexpr size_t maxPayload = 1024 * 1024;
        if (!key || keyLength < 32 || keyLength > 4096 || !payload
            || payloadLength > maxPayload || !signature)
        {
            return false;
        }

        std::vector<unsigned char> message;
        message.reserve(sizeof(domain) + payloadLength);
        message.insert(message.end(), domain, domain + sizeof(domain));
        message.insert(message.end(), payload, payload + payloadLength);

#ifndef RACING_USE_CNG
        hmac(reinterpret_cast<const unsigned char*>(key), keyLength, message.data(), message.size(), signature);
        Wipe(message.data(), message.size());
        return true;
#else
        BCRYPT_ALG_HANDLE algorithm = nullptr;
        BCRYPT_HASH_HANDLE hash = nullptr;
        DWORD objectLength = 0;
        DWORD bytesRead = 0;
        std::vector<unsigned char> object;
        NTSTATUS status = BCryptOpenAlgorithmProvider(
            &algorithm, BCRYPT_SHA256_ALGORITHM, nullptr, BCRYPT_ALG_HANDLE_HMAC_FLAG);
        if (status >= 0)
        {
            status = BCryptGetProperty(algorithm, BCRYPT_OBJECT_LENGTH,
                reinterpret_cast<PUCHAR>(&objectLength), sizeof(objectLength), &bytesRead, 0);
        }
        if (status >= 0)
        {
            object.resize(objectLength);
            status = BCryptCreateHash(algorithm, &hash, object.data(), objectLength,
                reinterpret_cast<PUCHAR>(const_cast<char*>(key)), static_cast<ULONG>(keyLength), 0);
        }
        if (status >= 0)
        {
            status = BCryptHashData(hash, message.data(), static_cast<ULONG>(message.size()), 0);
        }
        if (status >= 0)
        {
            status = BCryptFinishHash(hash, signature, 32, 0);
        }
        if (hash)
        {
            BCryptDestroyHash(hash);
        }
        if (algorithm)
        {
            BCryptCloseAlgorithmProvider(algorithm, 0);
        }
        if (!message.empty())
        {
            Wipe(message.data(), message.size());
        }
        if (!object.empty())
        {
            Wipe(object.data(), object.size());
        }
        return status >= 0;
#endif
    }

    bool VerifyPayload(const char* key, size_t keyLength, const char* payload, size_t payloadLength,
                       const unsigned char* signature, size_t signatureLength)
    {
        if (!signature || signatureLength != 32)
        {
            return false;
        }
        unsigned char expected[32] = {};
        if (!SignPayload(key, keyLength, payload, payloadLength, expected))
        {
            return false;
        }
        unsigned char difference = 0;
        for (size_t i = 0; i < sizeof(expected); ++i)
        {
            difference = static_cast<unsigned char>(difference | (expected[i] ^ signature[i]));
        }
        Wipe(expected, sizeof(expected));
        return difference == 0;
    }
}
