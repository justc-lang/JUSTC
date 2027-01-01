#!/bin/bash

# MIT License
#
# Copyright (c) 2025-2027 JustStudio. <https://juststudio.is-a.dev/>
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.

set -e

OUTPUT_DIR="${1:-dev}"
SAFE_DIR=$(echo "$OUTPUT_DIR" | sed 's|/|_|g') || "${{ env.DEFAULT_DIR }}"
mkdir -p "javascript/$SAFE_DIR"
GITHUB_EVENT="${2:-release}"

JUSTC_VERSION=$(justc --raw-version 2>/dev/null || echo "undefined")
JUSTC_NAME="The JUSTC Programming Language"
JUSTC_DOMAIN="justc.is-a.dev"
JUSTC_WEBSITE="https://$JUSTC_DOMAIN"
JUSTC_API="https://api.$JUSTC_DOMAIN"
JUSTC_LICENSE_LINK="$JUSTC_WEBSITE/license.txt"
JUSTC_LICENSE="MIT License. $JUSTC_LICENSE_LINK"

COPYRIGHT_YEARS="2025-2027"
COPYRIGHT_HOLDER="JustStudio. <https://juststudio.is-a.dev/>"
COPYRIGHT_HOLDER_FULL="$COPYRIGHT_HOLDER (The dot in \"JustStudio.\" is part of the name)"

OUTPUT_VERSION="$JUSTC_VERSION ($SAFE_DIR)"
if [[ "$JUSTC_VERSION" == "$SAFE_DIR" ]]; then
    OUTPUT_VERSION="$JUSTC_VERSION"
fi

DOMAINS_HPP="core/list/domains.hpp"
curl -fsSL "https://registry.justc.is-a.dev/domains/banned.json" -o domains.json && node scripts/domains.js $DOMAINS_HPP domains.json

emcc --version
EMCCVERSION=$(emcc --version)

echo "::group::emcc ports"
emcc --show-ports
echo "::endgroup::"

echo "::group::emcc help"
emcc --help
echo "::endgroup::"

echo $OUTPUT_DIR
echo $SAFE_DIR
echo $GITHUB_EVENT
echo "dirpath=$SAFE_DIR" >> $GITHUB_OUTPUT

OUTPUT_URL="$JUSTC_WEBSITE/$SAFE_DIR"
SOURCE_MAPPING_URL="$OUTPUT_URL/justc.js.map"

# wget -q https://github.com/WebAssembly/wabt/releases/download/1.0.34/wabt-1.0.34-ubuntu.tar.gz
# tar -xzf wabt-1.0.34-ubuntu.tar.gz
# sudo cp wabt-1.0.34/bin/* /usr/local/bin/
# rm -rf wabt-1.0.34 wabt-1.0.34-ubuntu.tar.gz

# Cereal v1.3.2
git clone --depth 1 --branch v1.3.2 https://github.com/USCiLab/cereal.git _deps/cereal-src
CEREAL_INCLUDE="-I./_deps/cereal-src/include"

ZLIB_FLAGS="-s USE_ZLIB=1"
BZIP2_FLAGS="-s USE_BZIP2=1"

# OpenSSL v3.5.7
OPENSSL_VERSION="3.5.7"
OPENSSL_SOURCE="_deps/openssl-$OPENSSL_VERSION"
OPENSSL_PREFIX="$PWD/openssl"
if [ ! -f "$OPENSSL_PREFIX/lib/libcrypto.a" ] || [ ! -f "$OPENSSL_PREFIX/include/openssl/evp.h" ]; then
    echo "::group::Building OpenSSL for Emscripten..."

    mkdir -p _deps
    if [ ! -f "$OPENSSL_SOURCE/Configure" ]; then
        rm -rf "$OPENSSL_SOURCE"
        git clone --depth 1 --branch "openssl-$OPENSSL_VERSION" \
            https://github.com/openssl/openssl.git "$OPENSSL_SOURCE"
    fi

    rm -rf "$OPENSSL_PREFIX"
    mkdir -p "$OPENSSL_PREFIX"

    cd "$OPENSSL_SOURCE"

    env \
        CC=emcc \
        AR=emar \
        RANLIB=emranlib \
        CFLAGS="-O3 -flto -ffunction-sections -fdata-sections" \
        CPPFLAGS="-DOPENSSL_NO_ASM" \
        ./Configure linux-generic32 \
            --prefix="$OPENSSL_PREFIX" \
            --openssldir="$OPENSSL_PREFIX/ssl" \
            --libdir=lib \
            no-asm \
            no-shared \
            no-module \
            no-tests \
            no-apps \
            no-docs \
            no-ssl \
            no-dtls \
            no-threads \
            no-thread-pool \
            no-async \
            no-engine \
            no-dso \
            no-legacy \
            no-comp \
            no-zlib \
            no-sock \
            no-posix-io \
            no-stdio \
            no-ui-console

    emmake make -j"$(nproc)" build_libs
    emmake make install_dev

    cd ../..

    if [ ! -f "$OPENSSL_PREFIX/lib/libcrypto.a" ] || [ ! -f "$OPENSSL_PREFIX/include/openssl/evp.h" ]; then
        echo "::error::OpenSSL build did not produce libcrypto.a and its headers"
        exit 1
    fi

    echo "::endgroup::"
else
    echo "::notice::OpenSSL found"
fi

# Zstandard v1.5.6
if [ ! -f "zstd/lib/libzstd.a" ]; then
    echo "::group::Building Zstandard for Emscripten..."
    git clone --depth 1 --branch v1.5.6 https://github.com/facebook/zstd.git
    cd zstd
    emmake make lib CC=emcc AR=emar
    cd ..
    echo "::endgroup::"
fi

# LZ4 v1.9.4
if [ ! -f "lz4/lib/liblz4.a" ]; then
    echo "::group::Building LZ4 for Emscripten..."
    git clone --depth 1 --branch v1.9.4 https://github.com/lz4/lz4.git
    cd lz4
    emmake make lib CC=emcc AR=emar
    cd ..
    echo "::endgroup::"
fi

# Snappy v1.1.10
if [ ! -f "snappy/build/libsnappy.a" ]; then
    echo "::group::Building Snappy for Emscripten..."
    git clone --depth 1 --branch 1.1.10 https://github.com/google/snappy.git
    cd snappy
    
    mkdir -p third_party/googletest
    git clone --depth 1 https://github.com/google/googletest.git third_party/googletest || echo "::warning::googletest clone failed"
    
    mkdir -p third_party/benchmark
    git clone --depth 1 https://github.com/google/benchmark.git third_party/benchmark || echo "::warning::benchmark clone failed"
    
    mkdir -p build
    cd build
    emcmake cmake .. \
        -DCMAKE_BUILD_TYPE=Release \
        -DBUILD_SHARED_LIBS=OFF \
        -DSNAPPY_BUILD_TESTS=OFF \
        -DSNAPPY_BUILD_BENCHMARKS=OFF \
        -DCMAKE_DISABLE_FIND_PACKAGE_OpenSSL=ON \
        -DCMAKE_CXX_FLAGS="-w" \
        -DCMAKE_C_FLAGS="-w" \
        -DSNAPPY_BUILD_TESTS=OFF \
        -DSNAPPY_BUILD_BENCHMARKS=OFF \
        -DCMAKE_POSITION_INDEPENDENT_CODE=ON
    emmake make -j$(nproc)
    cd ../..
    echo "::endgroup::"
fi

# LZMA (XZ Utils) v5.4.6
if [ ! -f "xz/build/liblzma.a" ]; then
    echo "::group::Building LZMA (XZ Utils) for Emscripten..."
    
    wget https://github.com/tukaani-project/xz/releases/download/v5.4.6/xz-5.4.6.tar.gz
    tar -xzf xz-5.4.6.tar.gz
    cd xz-5.4.6
    
    echo "Patching for Emscripten..."
    sed -i 's/AC_CHECK_FUNCS([pthread_sigmask])/AC_CHECK_FUNCS([pthread_sigmask], [], [AC_DEFINE([pthread_sigmask], [0], [Define to 0 if not available])])/' configure.ac
    
    emconfigure ./configure \
        --host=wasm32-unknown-emscripten \
        --disable-shared \
        --enable-static \
        --disable-xz \
        --disable-xzdec \
        --disable-lzmadec \
        --disable-lzmainfo \
        --disable-scripts \
        --disable-doc \
        --disable-nls \
        --disable-threads \
        --disable-sandbox \
        --disable-rpath \
        --disable-werror
    
    emmake make -j$(nproc)
    
    mkdir -p ../xz/build
    mkdir -p ../xz/include
    cp src/liblzma/.libs/liblzma.a ../xz/build/
    cp -r src/liblzma/api/* ../xz/include/
    cd ..
    
    echo "::endgroup::"
fi

COMPRESSION_FLAGS="$ZLIB_FLAGS $BZIP2_FLAGS"
ZSTD_FLAGS="-Izstd/lib -Lzstd/lib -lzstd"
LZ4_FLAGS="-Ilz4/lib -Llz4/lib -llz4"
SNAPPY_FLAGS="-Isnappy -Isnappy/build -Lsnappy/build -lsnappy"
LZMA_FLAGS="-Ixz/include -Lxz/build -llzma"
OPENSSL_FLAGS="-Iopenssl/include -Lopenssl/lib -lcrypto"

if [ -f "zstd/lib/libzstd.a" ]; then
    COMPRESSION_FLAGS="$COMPRESSION_FLAGS $ZSTD_FLAGS"
    echo "::notice::Zstd found"
else
    echo "::warning::Zstd not found"
fi

if [ -f "lz4/lib/liblz4.a" ]; then
    COMPRESSION_FLAGS="$COMPRESSION_FLAGS $LZ4_FLAGS"
    echo "::notice::LZ4 found"
else
    echo "::warning::LZ4 not found"
fi

if [ -f "snappy/build/libsnappy.a" ]; then
    COMPRESSION_FLAGS="$COMPRESSION_FLAGS $SNAPPY_FLAGS"
    echo "::notice::Snappy found"
else
    echo "::warning::Snappy not found"
fi

if [ -f "xz/build/liblzma.a" ]; then
    COMPRESSION_FLAGS="$COMPRESSION_FLAGS $LZMA_FLAGS"
    echo "::notice::LZMA found"
else
    echo "::warning::LZMA not found"
fi

if [ ! -f "third-party/promise-cpp/include/promise-cpp/promise.hpp" ]; then
    echo "::group::Downloading promise-cpp..."
    mkdir -p third-party
    git clone https://github.com/xhawk18/promise-cpp.git third-party/promise-cpp
    cd third-party/promise-cpp
    git checkout 556dce7183dc76a229e5f6f82bd5e7ef1203bbfd
    cd ../..
    echo "::endgroup::"
fi

SOURCE_FILES="core/entry/wasm.cpp core/lexer.cpp core/parser.cpp core/parser/json.cpp core/serializer/json.cpp core/keywords.cpp \
core/fetch.cpp core/serializer/xml.cpp core/serializer/yaml.cpp core/utility.cpp core/import.cpp core/built-in/http/http.cpp \
core/built-in/math/math.cpp core/built-in/binary/binary.cpp core/built-in/string/string.cpp core/unicode.cpp core/builtins.cpp core/serializer/justo.cpp \
core/parser/justo.cpp core/cpptypes.cpp core/justb.cpp core/compiler/justb.cpp core/loader/justb.cpp core/built-in/compression/compression.cpp \
core/numtypes.cpp core/lang/json.cpp"

LUAU_FILES="luau/Ast/src/Ast.cpp luau/Ast/src/Confusables.cpp luau/Ast/src/Lexer.cpp luau/Ast/src/Location.cpp luau/Ast/src/Parser.cpp \
luau/Common/src/StringUtils.cpp luau/Ast/src/TimeTrace.cpp luau/Compiler/src/Builtins.cpp luau/Compiler/src/BuiltinFolding.cpp \
luau/Compiler/src/BytecodeBuilder.cpp luau/Compiler/src/Compiler.cpp luau/Compiler/src/ConstantFolding.cpp luau/Compiler/src/CostModel.cpp \
luau/Compiler/src/lcode.cpp luau/Compiler/src/TableShape.cpp luau/Compiler/src/ValueTracking.cpp luau/VM/src/lapi.cpp luau/VM/src/laux.cpp \
luau/VM/src/lbaselib.cpp luau/VM/src/lbitlib.cpp luau/VM/src/lbuiltins.cpp luau/VM/src/lcorolib.cpp luau/VM/src/ldblib.cpp luau/VM/src/ldebug.cpp \
luau/VM/src/ldo.cpp luau/VM/src/lfunc.cpp luau/VM/src/lgc.cpp luau/VM/src/linit.cpp luau/VM/src/lmathlib.cpp luau/VM/src/lmem.cpp luau/VM/src/lobject.cpp \
luau/VM/src/loslib.cpp luau/VM/src/lperf.cpp luau/VM/src/lstate.cpp luau/VM/src/lstring.cpp luau/VM/src/lstrlib.cpp luau/VM/src/ltable.cpp \
luau/VM/src/ltablib.cpp luau/VM/src/ltm.cpp luau/VM/src/ludata.cpp luau/VM/src/lutf8lib.cpp luau/VM/src/lvmexecute.cpp luau/VM/src/lvmload.cpp \
luau/VM/src/lvmutils.cpp luau/Ast/src/Allocator.cpp luau/Ast/src/Cst.cpp luau/Ast/src/PrettyPrinter.cpp luau/Compiler/src/Types.cpp luau/VM/src/lbuffer.cpp \
luau/VM/src/lbuflib.cpp luau/VM/src/lgcdebug.cpp luau/VM/src/lnumprint.cpp luau/VM/src/lveclib.cpp"
LUAU_INCLUDE="-I./luau/Ast/include -I./luau/Common/include -I./luau/Compiler/include -I./luau/VM/include"

encode_wasm_str() {
    python3 -c '
import sys
b = sys.argv[1].encode("utf-8")
n = len(b)
leb = []
while True:
    byte = n & 0x7f
    n >>= 7
    if n != 0:
        leb.append(byte | 0x80)
    else:
        leb.append(byte)
        break
print(",".join(f"0x{x:02x}" for x in (bytes(leb) + b)))
' "$1"
}

COMMON_FLAGS="-s EXPORTED_FUNCTIONS=[\"_malloc\",\"_free\",\"_registerFunction\",\"_unregisterFunction\",\"_clearUserFunctions\",\"_registerGlobal\",\"_getGlobal\",\"_hasGlobal\",\
\"_unregisterGlobal\",\"_clearGlobals\",\"_registerPointer\",\"_getPointer\",\"_unregisterPointer\",\"_clearPointers\",\"_addVariableUpdateListener\",\"_clearVariableUpdateListeners\",\
\"_justoParse\",\"_lexer\",\"_parser\",\"_parse\",\"_free_string\",\"_version\",\"_load\",\"_unregisterClass\",\"_clearClasses\",\"_freePointer\",\"_clearJUSTCPointers\",\"_cleanup\",\
\"_has_luau\",\"_internal_luau_eval\",\"_internal_luau_comp\",\"_internal_zlib_comp\",\"_internal_zlib_dcmp\",\"_internal_gzip_comp\",\"_internal_gzip_dcmp\",\"_internal_bzip2_comp\",\
\"_internal_bzip2_dcmp\",\"_internal_lzma_comp\",\"_internal_lzma_dcmp\",\"_internal_zstd_comp\",\"_internal_zstd_dcmp\",\"_internal_lz4_comp\",\"_internal_lz4_dcmp\",\
\"_internal_snappy_comp\",\"_internal_snappy_dcmp\",\"_internal_deflate_comp\",\"_internal_deflate_dcmp\"] \
-s EXPORTED_RUNTIME_METHODS=[\"ccall\",\"cwrap\",\"addFunction\",\"removeFunction\",\"UTF8ToString\",\"stringToUTF8\",\"setValue\",\"getValue\",\"HEAPU8\",\"HEAP32\",\"HEAP16\",\
\"HEAP8\",\"stringToNewUTF8\"] \
-s MODULARIZE=1 \
-s EXPORT_ALL=1 \
-s ALLOW_MEMORY_GROWTH=1 \
-s INVOKE_RUN=0 \
-std=c++17 \
-s DISABLE_EXCEPTION_CATCHING=0 \
-s EXPORT_NAME='__justc__' \
-s ASSERTIONS=0 \
-s ASYNCIFY=1 \
-s FETCH=1 \
-O3 \
-flto \
-s TOTAL_STACK=32MB \
-s TOTAL_MEMORY=128MB \
-s AGGRESSIVE_VARIABLE_ELIMINATION=1 \
-s MAXIMUM_MEMORY=2048MB \
-s ALLOW_TABLE_GROWTH=1 \
--bind \
-s DEMANGLE_SUPPORT=0 \
-I./third-party \
$LUAU_INCLUDE $CEREAL_INCLUDE \
$COMPRESSION_FLAGS \
$OPENSSL_FLAGS \
-I./third-party/promise-cpp/include \
-DPROMISE_HEADONLY \
-DPROMISE_MULTITHREAD=0 \
-s USE_BOOST_HEADERS=1 \
-Wl,-u,scalbnl \
-msimd128 -mavx2 \
-DSECTION_JUSTC='\"\\\"$JUSTC_NAME\\\"\"' \
-DSECTION_WEBSITE='\"\\\"$JUSTC_WEBSITE\\\"\"' \
-DSECTION_LICENSE='\"\\\"$JUSTC_LICENSE\\\"\"' \
-DSECTION_COPYRIGHT='\"\\\"Copyright (c) $COPYRIGHT_YEARS $COPYRIGHT_HOLDER\\\"\"' \
-DSECTION_VERSION='\"\\\"$OUTPUT_VERSION\\\"\"' \
-DSECTION_VERSION_SHORT='\"\\\"$JUSTC_VERSION\\\"\"' \
-DSECTION_SMURL='$(encode_wasm_str $SOURCE_MAPPING_URL)' \
-Wl,--keep-section=justc \
-Wl,--keep-section=justc.website \
-Wl,--keep-section=justc.license \
-Wl,--keep-section=justc.copyright \
-Wl,--keep-section=justc.version \
-Wl,--keep-section=website \
-Wl,--keep-section=license \
-Wl,--keep-section=copyright \
-Wl,--keep-section=version \
-Wl,--keep-section=sourceMappingURL \
-sEMIT_PRODUCERS_SECTION=0 \
-fconstexpr-steps=10000000"

echo "::group::common_flags"
echo $COMMON_FLAGS
echo "::endgroup::"

WEB_FLAGS="-s ENVIRONMENT=web,worker \
-s ASYNCIFY_IMPORTS=['fetch','emscripten_fetch','emscripten_fetch_close','use_luau','emscripten_sleep']"
WEB_OUTPUT="javascript/$SAFE_DIR/justc.core.js"
WEB_OUTPUT_EXCLUDE_LUAU="javascript/$SAFE_DIR/justc_noluau.core.js"
WEB_OUTPUT_EXCLUDE_JUSTB="javascript/$SAFE_DIR/justc_nojustb.core.js"
WEB_OUTPUT_EXCLUDE_JUSTB_LUAU="javascript/$SAFE_DIR/justc_min.core.js"

NODE_FLAGS="-s ENVIRONMENT=node \
-s ASYNCIFY_IMPORTS=['fetch','emscripten_fetch','emscripten_fetch_close','emscripten_sleep']"
NODE_OUTPUT="javascript_output/$SAFE_DIR/justc.node.js"
NODE_OUTPUT_EXCLUDE_LUAU="javascript_output/$SAFE_DIR/justc_noluau.node.js"
NODE_OUTPUT_EXCLUDE_JUSTB="javascript_output/$SAFE_DIR/justc_nojustb.node.js"
NODE_OUTPUT_EXCLUDE_JUSTB_LUAU="javascript_output/$SAFE_DIR/justc_min.node.js"

JSOUT_DIR="javascript_output/$SAFE_DIR"

web() {
    echo "::group::core"

    set +e
    eval emcc $SOURCE_FILES core/lang/luau.cpp $LUAU_FILES \
        -o $WEB_OUTPUT \
        $COMMON_FLAGS \
        $WEB_FLAGS \
        -D __JUSTC_WEB__
    COMPILE_EXIT_CODE=$?
    set -e

    echo "::endgroup::"

    if [ $COMPILE_EXIT_CODE -ne 0 ]; then
        echo "::error::Failed to compile to justc.core.js"
        exit 1
    fi

    echo "::notice::Compiled to justc.core.js"
}
web_exclude_luau() {
    echo "::group::core_noluau"

    set +e
    eval emcc $SOURCE_FILES \
        -o $WEB_OUTPUT_EXCLUDE_LUAU \
        $COMMON_FLAGS \
        $WEB_FLAGS \
        -D __JUSTC_WEB__ \
        -D JUSTC_NOLUAU
    COMPILE_EXIT_CODE=$?
    set -e

    echo "::endgroup::"

    if [ $COMPILE_EXIT_CODE -ne 0 ]; then
        echo "::error::Failed to compile to justc_noluau.core.js"
        exit 1
    fi

    echo "::notice::Compiled to justc_noluau.core.js"
}
web_exclude_cereal() {
    echo "::group::core_nojustb"

    set +e
    eval emcc $SOURCE_FILES core/lang/luau.cpp $LUAU_FILES \
        -o $WEB_OUTPUT_EXCLUDE_JUSTB \
        $COMMON_FLAGS \
        $WEB_FLAGS \
        -D __JUSTC_WEB__ \
        -D JUSTC_NOCEREAL
    COMPILE_EXIT_CODE=$?
    set -e

    echo "::endgroup::"

    if [ $COMPILE_EXIT_CODE -ne 0 ]; then
        echo "::error::Failed to compile to justc_nojustb.core.js"
        exit 1
    fi

    echo "::notice::Compiled to justc_nojustb.core.js"
}
web_exclude_luau_cereal() {
    echo "::group::core_min"

    set +e
    eval emcc $SOURCE_FILES \
        -o $WEB_OUTPUT_EXCLUDE_JUSTB_LUAU \
        $COMMON_FLAGS \
        $WEB_FLAGS \
        -D __JUSTC_WEB__ \
        -D JUSTC_NOLUAU \
        -D JUSTC_NOCEREAL
    COMPILE_EXIT_CODE=$?
    set -e

    echo "::endgroup::"

    if [ $COMPILE_EXIT_CODE -ne 0 ]; then
        echo "::error::Failed to compile to justc_min.core.js"
        exit 1
    fi

    echo "::notice::Compiled to justc_min.core.js"
}

nodejs() {
    echo "::group::node"

    mkdir -p $JSOUT_DIR
    set +e
    eval emcc $SOURCE_FILES core/lang/luau.cpp $LUAU_FILES \
        -o $NODE_OUTPUT \
        $COMMON_FLAGS \
        $NODE_FLAGS
    COMPILE_EXIT_CODE=$?
    set -e
    
    echo "::endgroup::"

    if [ $COMPILE_EXIT_CODE -ne 0 ]; then
        echo "::error::Failed to compile to justc.node.js"
        exit 1
    fi

    echo "::notice::Compiled to justc.node.js"
}
nodejs_exclude_luau() {
    echo "::group::node_noluau"

    mkdir -p $JSOUT_DIR
    set +e
    eval emcc $SOURCE_FILES \
        -o $NODE_OUTPUT_EXCLUDE_LUAU \
        $COMMON_FLAGS \
        $NODE_FLAGS \
        -D JUSTC_NOLUAU
    COMPILE_EXIT_CODE=$?
    set -e
    
    echo "::endgroup::"

    if [ $COMPILE_EXIT_CODE -ne 0 ]; then
        echo "::error::Failed to compile to justc_noluau.node.js"
        exit 1
    fi

    echo "::notice::Compiled to justc_noluau.node.js"
}
nodejs_exclude_cereal() {
    echo "::group::node_nojustb"

    mkdir -p $JSOUT_DIR
    set +e
    eval emcc $SOURCE_FILES core/lang/luau.cpp $LUAU_FILES \
        -o $NODE_OUTPUT_EXCLUDE_JUSTB \
        $COMMON_FLAGS \
        $NODE_FLAGS \
        -D JUSTC_NOCEREAL
    COMPILE_EXIT_CODE=$?
    set -e
    
    echo "::endgroup::"

    if [ $COMPILE_EXIT_CODE -ne 0 ]; then
        echo "::error::Failed to compile to justc_nojustb.node.js"
        exit 1
    fi

    echo "::notice::Compiled to justc_nojustb.node.js"
}
nodejs_exclude_luau_cereal() {
    echo "::group::node_min"

    mkdir -p $JSOUT_DIR
    set +e
    eval emcc $SOURCE_FILES \
        -o $NODE_OUTPUT_EXCLUDE_JUSTB_LUAU \
        $COMMON_FLAGS \
        $NODE_FLAGS \
        -D JUSTC_NOLUAU \
        -D JUSTC_NOCEREAL
    COMPILE_EXIT_CODE=$?
    set -e
    
    echo "::endgroup::"

    if [ $COMPILE_EXIT_CODE -ne 0 ]; then
        echo "::error::Failed to compile to justc_min.node.js"
        exit 1
    fi

    echo "::notice::Compiled to justc_min.node.js"
}

web && nodejs
if [[ "$GITHUB_EVENT" == "release" ]]; then
    web_exclude_luau && \
    web_exclude_cereal && \
    web_exclude_luau_cereal && \
    nodejs_exclude_luau && \
    nodejs_exclude_cereal && \
    nodejs_exclude_luau_cereal
fi

mv javascript/$SAFE_DIR/justc.core.wasm $JSOUT_DIR/justc.wasm
if [[ "$GITHUB_EVENT" == "release" ]]; then
    mv javascript/$SAFE_DIR/justc_noluau.core.wasm $JSOUT_DIR/justc_noluau.wasm
    mv javascript/$SAFE_DIR/justc_nojustb.core.wasm $JSOUT_DIR/justc_nojustb.wasm
    mv javascript/$SAFE_DIR/justc_min.core.wasm $JSOUT_DIR/justc.min.wasm
fi

sed -i 's/justc\.core\.wasm/justc.wasm/g' javascript/$SAFE_DIR/justc.core.js
if [[ "$GITHUB_EVENT" == "release" ]]; then
    sed -i 's/justc_noluau\.core\.wasm/justc_noluau.wasm/g' javascript/$SAFE_DIR/justc_noluau.core.js
    sed -i 's/justc_nojustb\.core\.wasm/justc_nojustb.wasm/g' javascript/$SAFE_DIR/justc_nojustb.core.js
    sed -i 's/justc_min\.core\.wasm/justc.min.wasm/g' javascript/$SAFE_DIR/justc_min.core.js
fi

mv javascript/$SAFE_DIR/justc.core.js $JSOUT_DIR/justc.core.js
if [[ "$GITHUB_EVENT" == "release" ]]; then
    mv javascript/$SAFE_DIR/justc_noluau.core.js $JSOUT_DIR/justc_noluau.core.js
    mv javascript/$SAFE_DIR/justc_nojustb.core.js $JSOUT_DIR/justc_nojustb.core.js
    mv javascript/$SAFE_DIR/justc_min.core.js $JSOUT_DIR/justc.min.core.js
fi

mv javascript/core.js $JSOUT_DIR/justc.js
mv javascript/test.js $JSOUT_DIR/test.js

JUSTC_HELP=$(justc -h || echo "undefined")

if [[ "$JUSTC_VERSION" == "undefined" ]]; then
    echo -e "::error::Invalid JUSTC version" && exit 1
elif [[ "$JUSTC_HELP" == "undefined" ]]; then
    echo -e "::error::Invalid JUSTC --help" && exit 1
fi

JSONString() {
    local str="$1"
    local -i i len=${#str}
    local c
    local result=""
    local ord hex

    for (( i=0; i<len; i++ )); do
        c="${str:i:1}"
        case "$c" in
            '"') result+='\"' ;;
            '\\') result+='\\' ;;
            $'\b') result+='\b' ;;
            $'\f') result+='\f' ;;
            $'\n') result+='\n' ;;
            $'\r') result+='\r' ;;
            $'\t') result+='\t' ;;
            *)
                ord=$(printf '%d' "'$c")
                if (( ord < 0x20 || ord == 0x7F )); then
                    printf -v hex '\\u%04x' "$ord"
                    result+="$hex"
                else
                    result+="$c"
                fi
                ;;
        esac
    done

    echo -n "$result"
}
echo "console.log(\"$(JSONString "$JUSTC_HELP")\".replace(\" build type 0 (standard build)\",\"\"));" > javascript/help.js

printf "/*\n\n%s\n\n*/\n\n/*\n\n$JUSTC_NAME v$OUTPUT_VERSION\n$JUSTC_WEBSITE\nnpm i justc\n\n*/\n\n/*! JUSTC <$JUSTC_WEBSITE> (c) $COPYRIGHT_YEARS $COPYRIGHT_HOLDER_FULL $JUSTC_LICENSE_LINK */\n\n" "$(cat LICENSE)" > header.txt
echo "$JSOUT_DIR" > dir.txt

# for file in justc justc.node justc_noluau justc_noluau.node justc_nojustb justc_nojustb.node justc.min justc_min.node; do
#     if [ -f "$file" ]; then
#         wasm2wat $JSOUT_DIR/$file.wasm > $JSOUT_DIR/$file.wat
#         {
#             head -n1 "$JSOUT_DIR/$file.wat"
#             echo "  (@custom \"justc\" \"$JUSTC_NAME\")"
#             echo "  (@custom \"justc.website\" \"$JUSTC_WEBSITE\")"
#             echo "  (@custom \"justc.license\" \"$JUSTC_LICENSE\")"
#             echo "  (@custom \"justc.copyright\" \"Copyright (c) $COPYRIGHT_YEARS $COPYRIGHT_HOLDER\")"
#             echo "  (@custom \"justc.version\" \"$OUTPUT_VERSION\")"
#             tail -n +2 "$JSOUT_DIR/$file.wat"
#         } > $JSOUT_DIR/$file.tmp
#         wat2wasm $JSOUT_DIR/$file.tmp --enable-annotations -o $JSOUT_DIR/$file.wasm
#         rm -f $JSOUT_DIR/$file.tmp $JSOUT_DIR/$file.wat
#         echo "::notice::Updated $file.wasm"
#     fi
# done

npm i strc
mv javascript/compress.js $JSOUT_DIR/compress.js

mkdir -p $JSOUT_DIR/JUSTC/core
mkdir -p $JSOUT_DIR/JUSTC/javascript
srcfile=$JSOUT_DIR/JUSTC/index.json
echo "[" > $srcfile

SOURCE_FILES+=" core/entry/native.cpp core/lexer.h core/parser.h core/parser/json.hpp core/serializer/json.hpp core/keywords.h core/fetch.h core/version.h core/json.hpp \
core/serializer/xml.hpp core/serializer/yaml.hpp core/utility.h core/import.hpp core/parser.emscripten.h core/lang/js.cpp core/lang/js.hpp core/lang/luau.hpp \
core/built-in/http/http.hpp core/utility.emscripten.h core/built-in/math/math.hpp core/built-in/binary/binary.hpp core/built-in/s.hpp core/lexer.emscripten.h \
core/entry/lib.cpp core/entry/lib.hpp LICENSE README.md core/built-in/string/string.hpp core/unicode.hpp core/unicode.emscripten.h core/builtins.h core/global.h \
core/justo.hpp core/entry/types.hpp core/entry/impl.hpp core/serializer/justo.hpp core/parser/justo.hpp core/cpptypes.h core/justb.hpp core/compiler/justb.hpp \
core/loader/justb.hpp javascript/core.js javascript/core.d.ts core/just.config.js core/cli.js core/lang/luau.cpp core/built-in/window/window.cpp core/built-in/window/window.hpp \
core/built-in/compression/compression.hpp core/numtypes.h core/lang/json.hpp $DOMAINS_HPP"

for file in $SOURCE_FILES; do
    if [ -f "$file" ]; then
        echo "\"$OUTPUT_URL/JUSTC/$file\"," >> $srcfile
        node $JSOUT_DIR/compress.js $file || echo "::error::Failed to compress"
        mkdir -p $JSOUT_DIR/JUSTC/$(dirname $file)
        cp $file $JSOUT_DIR/JUSTC/$file
    fi
done
head -c-2 $srcfile > $srcfile.tmp && mv $srcfile.tmp $srcfile
echo ",\"$JUSTC_WEBSITE/license.txt\"]" >> $srcfile
cp javascript/core.txt $JSOUT_DIR/JUSTC/javascript/core.js
cp javascript/index.d.txt $JSOUT_DIR/JUSTC/javascript/core.d.ts
cp javascript/cli.js.txt $JSOUT_DIR/JUSTC/javascript/cli.js
cp javascript/help.js $JSOUT_DIR/JUSTC/javascript/help.js
echo "{\"version\":3,\"file\":\"$OUTPUT_URL/justc.js\",\"sources\":$(cat $srcfile),\"mappings\":\"\"}" > $JSOUT_DIR/justc.js.map
echo "//# sourceMappingURL=$SOURCE_MAPPING_URL" > footer.txt

mv javascript/test.html $JSOUT_DIR/test.html
mv javascript/test.css $JSOUT_DIR/docs.css
mv javascript/test.justc $JSOUT_DIR/test.justc
rm -f $JSOUT_DIR/compress.js

cp $JSOUT_DIR/justc.js $JSOUT_DIR/index.js
mv javascript/index.d.ts $JSOUT_DIR/index.d.ts
mv javascript/cli.js.txt $JSOUT_DIR/cli.js
mv javascript/help.js $JSOUT_DIR/help.js
node javascript/npm.js "$JUSTC_VERSION" && mv javascript/package.json $JSOUT_DIR/package.json
mv javascript/monaco.js $JSOUT_DIR/monaco.js

cp README.md $JSOUT_DIR/JUSTC/javascript/README.md
cp README.md $JSOUT_DIR/README.md

printf "#!/usr/bin/env node\n\n%s" "$(cat $JSOUT_DIR/cli.js)" > temp.js && mv temp.js "$JSOUT_DIR/cli.js"

mkdir -p $JSOUT_DIR/.github/workflows
cp javascript/workflow.yml $JSOUT_DIR/.github/workflows/publish.yml

for FILE in $JSOUT_DIR/*; do
    echo "::debug::$FILE"
done

ls -la $JSOUT_DIR/
file $JSOUT_DIR/justc.wasm
hexdump -C $JSOUT_DIR/justc.wasm | head -20
