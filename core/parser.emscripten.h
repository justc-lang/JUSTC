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

#pragma once

#ifdef __EMSCRIPTEN__
    #include <emscripten.h>

    #ifndef __JUSTC_WEB__ // non-browser environment

        EM_JS(void, warn_unsupported_js_type, (const char* timestamp, const char* value, const char* position), {
            console.warn('[JUSTC] (' + UTF8ToString(timestamp) + ') Unsupported JavaScript output type ("' + UTF8ToString(value) + '") was converted to a string at', UTF8ToString(position));
        });

        EM_JS(void, warn_js_disabled, (const char* position, const char* token_value, const char* timestamp), {
            console.warn('[JUSTC] (' + UTF8ToString(timestamp) + ') Running lexer and parser only - Cannot run JavaScript', '"' + UTF8ToString(token_value) + '"', 'at', UTF8ToString(position));
        });
        EM_JS(void, warn_js_disabled_by_justc, (const char* position, const char* token_value, const char* timestamp), {
            console.warn('[JUSTC] (' + UTF8ToString(timestamp) + ') JavaScript disallowed - Cannot run JavaScript', '"' + UTF8ToString(token_value) + '"', 'at', UTF8ToString(position));
        });
        EM_JS(void, warn_cant_enable_js, (const char* position, const char* timestamp, const char* filename, const char* filetype), {
            console.warn('[JUSTC] (' + UTF8ToString(timestamp) + ') Attempt to allow JavaScript at <import', UTF8ToString(filetype), '"'+UTF8ToString(filename)+'">', 'at', UTF8ToString(position));
        });

        EM_JS(void, warn_luau_disabled, (const char* position, const char* token_value, const char* timestamp), {
            console.warn('[JUSTC] (' + UTF8ToString(timestamp) + ') Running lexer and parser only - Cannot run Luau', '"' + UTF8ToString(token_value) + '"', 'at', UTF8ToString(position));
        });
        EM_JS(void, warn_luau_disabled_by_justc, (const char* position, const char* token_value, const char* timestamp), {
            console.warn('[JUSTC] (' + UTF8ToString(timestamp) + ') Luau disallowed - Cannot run Luau', '"' + UTF8ToString(token_value) + '"', 'at', UTF8ToString(position));
        });
        EM_JS(void, warn_cant_enable_luau, (const char* position, const char* timestamp, const char* filename, const char* filetype), {
            console.warn('[JUSTC] (' + UTF8ToString(timestamp) + ') Attempt to allow Luau at <import', UTF8ToString(filetype), '"'+UTF8ToString(filename)+'">', 'at', UTF8ToString(position));
        });

        EM_JS(void, warn_exec_disabled, (const char* position, const char* name, const char* timestamp), {
            console.warn('[JUSTC] (' + UTF8ToString(timestamp) + ') Running lexer and parser only - Cannot execute function ', '"' + UTF8ToString(name) + '"', 'at', UTF8ToString(position), '\nUse JUSTC.execute for functions.');
        });

        EM_JS(void, warn_int128, (const char* position, const char* timestamp), {
            console.warn('[JUSTC] (' + UTF8ToString(timestamp) + ') C++ int128 overflow at ', UTF8ToString(position));
        });

    #else // browser environment

        EM_JS(void, warn_unsupported_js_type, (const char* timestamp, const char* value, const char* position), {
            console.warn(
                '%c JUSTC Warning: %c Unsupported JavaScript output type ("' + UTF8ToString(value) + '") was converted to a string at ' + UTF8ToString(position) + " %c\n(" + UTF8ToString(timestamp) + ")",
                "background: #6e3bf3; color: #fff; padding: 2px 5px; font-size: 10px; border-radius: 5px 0px 0px 5px;",
                "background: #4b2e1e; color: #ecbf95; padding: 2px 5px; font-size: 10px; border-radius: 0px 5px 5px 0px;", ""
            );
        });

        EM_JS(void, warn_js_disabled, (const char* position, const char* token_value, const char* timestamp), {
            console.warn(
                '%c JUSTC Warning: %c Running lexer and parser only - Cannot run JavaScript "' + UTF8ToString(token_value) + '" at ' + UTF8ToString(position) + " %c\n(" + UTF8ToString(timestamp) + ")",
                "background: #6e3bf3; color: #fff; padding: 2px 5px; font-size: 10px; border-radius: 5px 0px 0px 5px;",
                "background: #4b2e1e; color: #ecbf95; padding: 2px 5px; font-size: 10px; border-radius: 0px 5px 5px 0px;", ""
            );
        });
        EM_JS(void, warn_js_disabled_by_justc, (const char* position, const char* token_value, const char* timestamp), {
            console.warn(
                '%c JUSTC Warning: %c JavaScript disallowed - Cannot run JavaScript "' + UTF8ToString(token_value) + '" at ' + UTF8ToString(position) + " %c\n(" + UTF8ToString(timestamp) + ")",
                "background: #6e3bf3; color: #fff; padding: 2px 5px; font-size: 10px; border-radius: 5px 0px 0px 5px;",
                "background: #4b2e1e; color: #ecbf95; padding: 2px 5px; font-size: 10px; border-radius: 0px 5px 5px 0px;", ""
            );
        });
        EM_JS(void, warn_cant_enable_js, (const char* position, const char* timestamp, const char* filename, const char* filetype), {
            console.warn(
                '%c JUSTC Warning: %c Attempt to allow JavaScript at <import ' + UTF8ToString(filetype) + ' "' + UTF8ToString(filename) + '"> at ' + UTF8ToString(position) + ' %c\n(' + UTF8ToString(timestamp) + ")",
                "background: #6e3bf3; color: #fff; padding: 2px 5px; font-size: 10px; border-radius: 5px 0px 0px 5px;",
                "background: #4b2e1e; color: #ecbf95; padding: 2px 5px; font-size: 10px; border-radius: 0px 5px 5px 0px;", ""
            );
        });

        EM_JS(void, warn_luau_disabled, (const char* position, const char* token_value, const char* timestamp), {
            console.warn(
                '%c JUSTC Warning: %c Running lexer and parser only - Cannot run Luau "' + UTF8ToString(token_value) + '" at ' + UTF8ToString(position) + " %c\n(" + UTF8ToString(timestamp) + ")",
                "background: #6e3bf3; color: #fff; padding: 2px 5px; font-size: 10px; border-radius: 5px 0px 0px 5px;",
                "background: #4b2e1e; color: #ecbf95; padding: 2px 5px; font-size: 10px; border-radius: 0px 5px 5px 0px;", ""
            );
        });
        EM_JS(void, warn_luau_disabled_by_justc, (const char* position, const char* token_value, const char* timestamp), {
            console.warn(
                '%c JUSTC Warning: %c Luau disallowed - Cannot run Luau "' + UTF8ToString(token_value) + '" at ' + UTF8ToString(position) + " %c\n(" + UTF8ToString(timestamp) + ")",
                "background: #6e3bf3; color: #fff; padding: 2px 5px; font-size: 10px; border-radius: 5px 0px 0px 5px;",
                "background: #4b2e1e; color: #ecbf95; padding: 2px 5px; font-size: 10px; border-radius: 0px 5px 5px 0px;", ""
            );
        });
        EM_JS(void, warn_cant_enable_luau, (const char* position, const char* timestamp, const char* filename, const char* filetype), {
            console.warn(
                '%c JUSTC Warning: %c Attempt to allow Luau at <import ' + UTF8ToString(filetype) + ' "' + UTF8ToString(filename) + '"> at ' + UTF8ToString(position) + ' %c\n(' + UTF8ToString(timestamp) + ")",
                "background: #6e3bf3; color: #fff; padding: 2px 5px; font-size: 10px; border-radius: 5px 0px 0px 5px;",
                "background: #4b2e1e; color: #ecbf95; padding: 2px 5px; font-size: 10px; border-radius: 0px 5px 5px 0px;", ""
            );
        });

        EM_JS(void, warn_exec_disabled, (const char* position, const char* name, const char* timestamp), {
            console.warn(
                '%c JUSTC Warning: %c Running lexer and parser only - Cannot execute function "' + UTF8ToString(name) + '" at ' + UTF8ToString(position) + " %c\n(" + UTF8ToString(timestamp) + ") Use JUSTC.execute for functions.",
                "background: #6e3bf3; color: #fff; padding: 2px 5px; font-size: 10px; border-radius: 5px 0px 0px 5px;",
                "background: #4b2e1e; color: #ecbf95; padding: 2px 5px; font-size: 10px; border-radius: 0px 5px 5px 0px;", ""
            );
        });

        EM_JS(void, warn_int128, (const char* position, const char* timestamp), {
            console.warn(
                '%c JUSTC Warning: %c C++ int128 overflow at ' + UTF8ToString(position) + " %c\n(" + UTF8ToString(timestamp) + ")",
                "background: #6e3bf3; color: #fff; padding: 2px 5px; font-size: 10px; border-radius: 5px 0px 0px 5px;",
                "background: #4b2e1e; color: #ecbf95; padding: 2px 5px; font-size: 10px; border-radius: 0px 5px 5px 0px;", ""
            );
        });

        // Window

        EM_JS(void, show_window, (const char* handle, const char* div), {
            const w = document.getElementById(UTF8ToString(handle));
            if (w != null) w.style.display = 'block';
            else {
                const e = document.createElement('div');
                e.innerHTML = UTF8ToString(div);
                document.body.append(e.firstChild);
            }
        });

        EM_JS(void, hide_window, (const char* handle), {
            const w = document.getElementById(UTF8ToString(handle));
            if (w != null) w.style.display = 'none';
        });

        EM_JS(void, close_window, (const char* handle), {
            const w = document.getElementById(UTF8ToString(handle));
            if (w != null) w.remove();
        });

    #endif

#endif
