#include "../../../src/map/utils/racingpayloadcrypto.h"

#include <cstdio>
#include <cstring>
#include <iostream>
#include <string>
#include <vector>

namespace
{
    // MSVC provides sscanf_s; Linux/macOS use sscanf.
#ifndef _MSC_VER
#define sscanf_s sscanf
#endif

    bool fromHex(const char* text, std::string& output)
    {
        const std::string input(text);
        if (input.size() % 2 != 0)
            return false;
        output.clear();
        for (size_t i = 0; i < input.size(); i += 2)
        {
            unsigned value = 0;
            if (sscanf_s(input.substr(i, 2).c_str(), "%2x", &value) != 1)
                return false;
            output.push_back(static_cast<char>(value));
        }
        return true;
    }

    void printHex(const unsigned char* bytes, size_t length)
    {
        static const char digits[] = "0123456789abcdef";
        for (size_t i = 0; i < length; ++i)
        {
            std::cout << digits[bytes[i] >> 4] << digits[bytes[i] & 15];
        }
        std::cout << '\n';
    }
} // namespace

int main(int argc, char** argv)
{
    if (argc == 4 && std::string(argv[1]) == "sign")
    {
        std::string key, payload;
        if (!fromHex(argv[2], key) || !fromHex(argv[3], payload))
            return 2;
        unsigned char signature[32] = {};
        if (!racingpayloadcrypto::SignPayload(key.data(), key.size(), payload.data(), payload.size(), signature))
            return 3;
        printHex(signature, sizeof(signature));
        return 0;
    }
    if (argc == 5 && std::string(argv[1]) == "verify")
    {
        std::string key, payload, signature;
        if (!fromHex(argv[2], key) || !fromHex(argv[3], payload) || !fromHex(argv[4], signature))
            return 2;
        const bool valid = racingpayloadcrypto::VerifyPayload(
            key.data(), key.size(), payload.data(), payload.size(),
            reinterpret_cast<const unsigned char*>(signature.data()), signature.size());
        std::cout << (valid ? "1\n" : "0\n");
        return 0;
    }
    return 1;
}
