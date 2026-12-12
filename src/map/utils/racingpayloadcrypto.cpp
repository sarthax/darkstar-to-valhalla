#include "racingpayloadcrypto.h"

#include <algorithm>
#include <vector>
#include <windows.h>
#include <bcrypt.h>

namespace racingpayloadcrypto
{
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
            SecureZeroMemory(message.data(), message.size());
        }
        if (!object.empty())
        {
            SecureZeroMemory(object.data(), object.size());
        }
        return status >= 0;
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
        SecureZeroMemory(expected, sizeof(expected));
        return difference == 0;
    }
}
