/*

MIT License

Copyright (c) 2025-2026 JustStudio. <https://juststudio.is-a.dev/>

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

*/

#ifndef HASH_HPP
#define HASH_HPP

#include <cstdint>
#include <cstddef>
#include <array>
#include <vector>
#include <string>
#include <stdexcept>

#include <zlib.h>
#include <lzma.h>
#ifndef __EMSCRIPTEN__
    #include <openssl/evp.h>
#endif

namespace HASH {

    using SHA256Digest = std::array<uint8_t, 32>;

    // CRC-32 (IEEE 802.3)
    inline uint32_t CRC32(const void* data, size_t size) { // CRC-32 (IEEE 802.3)
        if (size == 0) return static_cast<uint32_t>(::crc32_z(0L, Z_NULL, 0));
        if (data == nullptr) throw std::invalid_argument("CRC32: null data");

        return static_cast<uint32_t>(::crc32_z(0L, static_cast<const Bytef*>(data), size));
    }

    inline uint32_t Adler32(const void* data, size_t size) { // Adler-32
        if (size == 0) return static_cast<uint32_t>(::adler32_z(0L, Z_NULL, 0));
        if (data == nullptr) throw std::invalid_argument("Adler32: null data");

        return static_cast<uint32_t>(::adler32_z(0L, static_cast<const Bytef*>(data), size));
    }

    inline uint64_t CRC64(const void* data, size_t size) { // CRC-64 (ECMA-182)
        if (size == 0) return 0;
        if (data == nullptr) throw std::invalid_argument("CRC64: null data");

        return ::lzma_crc64(static_cast<const uint8_t*>(data), size, 0);
    }

    inline SHA256Digest SHA256(const void* data, size_t size) { // SHA-256
        if (size != 0 && data == nullptr) throw std::invalid_argument("SHA256: null data");

        SHA256Digest result{};
        unsigned int resultSize = 0;

        static constexpr uint8_t emptyData = 0;
        const void* input = size == 0 ? &emptyData : data;

        #ifndef __EMSCRIPTEN__
            if (
                EVP_Digest(
                    input,
                    size,
                    result.data(),
                    &resultSize,
                    EVP_sha256(),
                    nullptr
                ) != 1
            ) throw std::runtime_error("SHA256 calculation failed");
        #else
            throw std::runtime_error("SHA256 is not supported on JUSTC WebAssembly builds");
        #endif

        if (resultSize != result.size()) throw std::runtime_error("Unexpected SHA256 digest size");

        return result;
    }

    inline uint32_t CRC32(const std::vector<uint8_t>& data) {
        return CRC32(data.data(), data.size());
    }

    inline uint32_t Adler32(const std::vector<uint8_t>& data) {
        return Adler32(data.data(), data.size());
    }

    inline uint64_t CRC64(const std::vector<uint8_t>& data) {
        return CRC64(data.data(), data.size());
    }

    inline SHA256Digest SHA256(const std::vector<uint8_t>& data) {
        return SHA256(data.data(), data.size());
    }

    inline uint32_t CRC32(const std::string& data) {
        return CRC32(data.data(), data.size());
    }

    inline uint32_t Adler32(const std::string& data) {
        return Adler32(data.data(), data.size());
    }

    inline uint64_t CRC64(const std::string& data) {
        return CRC64(data.data(), data.size());
    }

    inline SHA256Digest SHA256(const std::string& data) {
        return SHA256(data.data(), data.size());
    }

}

#endif
