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

#ifndef JUSTC_LIB_H
#define JUSTC_LIB_H

#include <variant>
#include <vector>
#include <string>
#include <map>

#include "types.hpp"

#include "../lexer.h"
#include "../parser.h"
#include "../version.h"

#ifdef _WIN32
    #ifdef JUSTC_BUILD
        #define JUSTC_API __declspec(dllexport)
    #else
        #define JUSTC_API __declspec(dllimport)
    #endif
#else
    #define JUSTC_API __attribute__((visibility("default")))
#endif

namespace JUSTC {

inline const std::string Version = JUSTC_VERSION;

class JUSTC_API API {
private:
    static Value convertFromCore(const ::Value& value);
    static ::Value convertToCore(const Value& value);

public:

    static Object parse(
        const std::string& code,
        bool execute=true,
        bool async=false
    );

    static std::string stringify(
        const Object& object
    );

    static std::pair<
        std::string,
        std::vector<ParserToken>
    > lexer(
        const std::string& code
    );

    static ParseResult parser(
        const std::vector<ParserToken>& tokens,
        bool execute=true,
        bool async=false,
        const std::string& input=""
    );
};

}

#endif

#ifdef JUSTC_IMPLEMENTATION
#include "impl.hpp"
#endif
