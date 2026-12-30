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

#include "numtypes.h"

const std::vector<char> numtypes = {
    // Integers
    'y', //    8 bits (Int8)     // char
    's', //   16 bits (Int16)    // short
    'i', //   32 bits (Int32)    // int
    'l', //   64 bits (Int64)    // long long
    'z', //  128 bits (Int128)
    't', //  256 bits (Int256)
    'w', //  512 bits (Int512)
    'g', // 1024 bits (Int1024)

    // Unsigned integers
    'Y', //    8 bits (UInt8)    // unsigned char
    'S', //   16 bits (UInt16)   // unsigned short
    'u', //   32 bits (UInt32)   // unsigned int
    'L', //   64 bits (UInt64)   // unsigned long long
    'Z', //  128 bits (UInt128)
    'T', //  256 bits (UInt256)
    'W', //  512 bits (UInt512)
    'G', // 1024 bits (UInt1024)
    
    // Clamped unsigned integers
    'c', //    8 bits (CUInt8)
    'C', //   16 bits (CUInt16)
    'v', //   32 bits (CUInt32)
    'V', //   64 bits (CUInt64)
    'k', //  128 bits (CUInt128)
    'K', //  256 bits (CUInt256)
    'j', //  512 bits (CUInt512)
    'J', // 1024 bits (CUInt1024)
    
    // Floating-point numbers
    'h', //   16 bits (Float16)
    'b', //   16 bits (BFloat16)
    'f', //   32 bits (Float32)  // float
    'd', //   64 bits (Float64)  // double
    'q', //  128 bits (Float128)
    'o', //  256 bits (Float256)
    'p', //  512 bits (Float512)
    'm', // 1024 bits (Float1024)
    
    // BigNum
    'n',
    
    // Rational
    'r',
    
    '_',
};
