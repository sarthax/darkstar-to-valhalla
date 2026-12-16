#ifndef _RACING_PAYLOAD_CRYPTO_H
#define _RACING_PAYLOAD_CRYPTO_H

#include <cstddef>

namespace racingpayloadcrypto
{
    bool SignPayload(const char* key, size_t keyLength, const char* payload, size_t payloadLength,
                     unsigned char signature[32]);
    bool VerifyPayload(const char* key, size_t keyLength, const char* payload, size_t payloadLength,
                       const unsigned char* signature, size_t signatureLength);
}

#endif
