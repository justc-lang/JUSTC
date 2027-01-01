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

#ifndef BANNED_DOMAINS
#define BANNED_DOMAINS

#include <array>
#include <algorithm>
#include <string_view>

inline constexpr std::array<std::string_view, 1> banned_domains = {
    "example.com" // this is getting replaced before compilation in javascript/compile.sh
};

inline constexpr int compare_domain(std::string_view a, std::string_view b) {
    const auto lower = [](unsigned char c) constexpr -> unsigned char {
        return c >= 'A' && c <= 'Z' ? c + ('a' - 'A') : c;
    };

    const size_t count = a.size() < b.size() ? a.size() : b.size();

    for (size_t i = 0; i < count; ++i) {
        const auto ca = lower(static_cast<unsigned char>(a[i]));
        const auto cb = lower(static_cast<unsigned char>(b[i]));

        if (ca < cb) return -1;
        if (ca > cb) return 1;
    }

    if (a.size() < b.size()) return -1;
    if (a.size() > b.size()) return 1;

    return 0;
}

inline bool is_banned_domain(std::string_view loc) {
    if (!loc.empty() && loc.back() == '.') {
        loc.remove_suffix(1);
    }

    if (loc.empty()) return false;

    size_t start = 0;

    while (true) {
        const std::string_view candidate = loc.substr(start);

        const auto it = std::lower_bound(
            banned_domains.begin(),
            banned_domains.end(),
            candidate,
            [](std::string_view a, std::string_view b) {
                return compare_domain(a, b) < 0;
            }
        );

        if (it != banned_domains.end() && compare_domain(*it, candidate) == 0) {
            return true;
        }

        const size_t dot = loc.find('.', start);

        if (dot == std::string_view::npos) {
            break;
        }

        start = dot + 1;
    }

    return false;
}

inline bool is_banned_domain(const char* loc) {
    return loc && is_banned_domain(std::string_view(loc));
}

#endif
