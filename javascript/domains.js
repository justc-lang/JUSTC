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

const [file, array] = process.argv.slice(2);
const fs = require('fs');
const parsed = [ ...new Set(JSON.parse(fs.readFileSync(array, "utf8")))].sort();

if (!Array.isArray(parsed)) console.log("::error:: Got non-array input");
else try {
    const original = fs.readFileSync(file, "utf8");
    console.log(original);

    const modified = original.replace(
        "inline constexpr std::array<std::string_view, 1> banned_domains = {",
        `inline constexpr std::array<std::string_view, ${parsed.length}> banned_domains = {`
    ).replace(
        `    "example.com" // this is getting replaced before compilation in javascript/compile.sh`,
        `    "${parsed.join('",\n    "')}"`
    );
    console.log(modified);

    const tmp = `${file}.tmp`;
    fs.writeFileSync(tmp, modified, 'utf8');
    fs.renameSync(tmp, file);
} catch (error) {
    console.log('::error::', file, error);
};
