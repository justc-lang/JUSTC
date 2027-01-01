/*

MIT License

Copyright (c) 2025-2027 JustStudio. <https://juststudio.is-a.dev/>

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

#ifndef URL_HPP
#define URL_HPP

#include <string>
#include <string_view>
#include <cstdint>
#include <cstdlib>
#include <climits>

#ifdef __EMSCRIPTEN__

    #include <emscripten.h>

    EM_JS(uint32_t, justc_url_parse_js,
        (const char* input, int length), {

        try {
            const url = new URL(UTF8ToString(input, length));

            const values = [
                url.href,
                url.origin,
                url.protocol,
                url.username,
                url.password,
                url.hostname,
                url.port,
                url.pathname,
                url.search,
                url.hash
            ];

            const pointers = [];

            try {
                for (const value of values) {
                    const pointer = stringToNewUTF8(value);

                    if (!pointer)
                        throw new Error("Allocation failed");

                    pointers.push(pointer);
                }

                const array = _malloc(pointers.length * 4);

                if (!array)
                    throw new Error("Allocation failed");

                for (let i = 0; i < pointers.length; i++)
                    HEAPU32[(array >> 2) + i] = pointers[i];

                return array;
            } catch (error) {
                for (const pointer of pointers)
                    _free(pointer);

                throw error;
            }
        } catch (error) {
            return 0;
        }
    });

#else

    #include <upa/url.h>

#endif

class URL {
public:
    std::string href;
    std::string origin;

    std::string protocol;
    std::string username;
    std::string password;

    std::string hostname;
    std::string port;

    std::string pathname;
    std::string search;
    std::string hash;

    bool valid = false;

    URL() = default;

    explicit URL(std::string_view input) {
        parse(input);
    }

    bool parse(std::string_view input) {
        clear();

        if (input.find('\0') != std::string_view::npos)
            return false;

        if (input.size() > static_cast<std::size_t>(INT_MAX))
            return false;

        const std::string source(input);

        #ifdef __EMSCRIPTEN__

            constexpr std::size_t PART_COUNT = 10;

            const uint32_t raw = justc_url_parse_js(
                source.data(),
                static_cast<int>(source.size())
            );

            if (!raw)
                return false;

            struct JSResult {
                uint32_t* data;

                ~JSResult() {
                    if (!data)
                        return;

                    for (std::size_t i = 0; i < PART_COUNT; ++i) {
                        std::free(
                            reinterpret_cast<void*>(
                                static_cast<std::uintptr_t>(data[i])
                            )
                        );
                    }

                    std::free(data);
                }

                static constexpr std::size_t PART_COUNT = 10;
            };

            JSResult result{
                reinterpret_cast<uint32_t*>(
                    static_cast<std::uintptr_t>(raw)
                )
            };

            auto get = [&](std::size_t index) -> std::string {
                return std::string(
                    reinterpret_cast<const char*>(
                        static_cast<std::uintptr_t>(result.data[index])
                    )
                );
            };

            href     = get(0);
            origin   = get(1);
            protocol = get(2);
            username = get(3);
            password = get(4);
            hostname = get(5);
            port     = get(6);
            pathname = get(7);
            search   = get(8);
            hash     = get(9);

        #else

            upa::url parsed;

            if (!upa::success(parsed.parse(source)))
                return false;

            href     = parsed.href();
            origin   = parsed.origin();
            protocol = parsed.protocol();
            username = parsed.username();
            password = parsed.password();
            hostname = parsed.hostname();
            port     = parsed.port();
            pathname = parsed.pathname();
            search   = parsed.search();
            hash     = parsed.hash();

        #endif

        valid = true;
        return true;
    }

    void clear() {
        href.clear();
        origin.clear();

        protocol.clear();
        username.clear();
        password.clear();

        hostname.clear();
        port.clear();

        pathname.clear();
        search.clear();
        hash.clear();

        valid = false;
    }

    explicit operator bool() const noexcept {
        return valid;
    }

    const std::string& toString() const noexcept {
        return href;
    }
};

#endif
