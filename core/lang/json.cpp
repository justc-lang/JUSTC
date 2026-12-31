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

#include "json.hpp"

#include <nlohmann/json.hpp>

#include <cstdint>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>

namespace {

using Json = nlohmann::json;

Value convertJsonValue(const Json& json) {
    if (json.is_null()) {
        return Value::createNull();
    }

    if (json.is_boolean()) {
        return Value::createBoolean(json.get<bool>());
    }

    if (json.is_string()) {
        return Value::createString(json.get<std::string>());
    }

    if (json.is_number_unsigned()) {
        return Value::createNumberWithType<std::uint64_t>(
            json.get<std::uint64_t>(),
            NumericType::UINT64
        );
    }

    if (json.is_number_integer()) {
        return Value::createNumberWithType<std::int64_t>(
            json.get<std::int64_t>(),
            NumericType::INT64
        );
    }

    if (json.is_number_float()) {
        return Value::createNumber(json.get<double>());
    }

    if (json.is_array()) {
        std::vector<Value> elements;
        elements.reserve(json.size());

        for (const auto& element : json) {
            elements.push_back(convertJsonValue(element));
        }

        return Value::createJsonArray(elements);
    }

    if (json.is_object()) {
        std::unordered_map<std::string, Value> properties;
        properties.reserve(json.size());

        for (auto it = json.begin(); it != json.end(); ++it) {
            properties.emplace(it.key(), convertJsonValue(it.value()));
        }

        return Value::createJsonObject(properties);
    }

    throw std::runtime_error("Unsupported JSON value type.");
}

}

namespace JUSTC_JSON {

Value parse(const std::string& source) {
    const Json document = Json::parse(source);
    return convertJsonValue(document);
}

}

