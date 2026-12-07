/* Copyright (c) 2020-2026, Arm Limited and Contributors
 * Copyright (c) 2026, Sascha Willems
 *
 * SPDX-License-Identifier: Apache-2.0
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import glsl;

[[vk::constant_id(0)]] const uint WIDTH = 1;
[[vk::constant_id(1)]] const uint HEIGHT = 1;

[[vk::binding(0, 0)]] StructuredBuffer<half4> blob_data;
[[vk::binding(1, 0)]] [[vk::image_format("rgba16f")]] RWTexture2D<float4> o_results;

struct Registers
{
    uint num_blobs_and_seed;
    int range;
};
[[vk::push_constant]] Registers registers;

half4 compute_blob(half2 pos, half4 blob, half seed)
{
    half2 offset = pos - blob.xy;
    half4 rg_offset = offset.xxyy * half4(half(0.95), half(1.0), half(0.95), half(1.0));
    half4 bs_offset = offset.xxyy * half4(half(1.05), half(1.1) + seed, half(1.05), half(1.1) + seed);
    half4 rg_dot = rg_offset * rg_offset;
    half4 bs_dot = bs_offset * bs_offset;
    half4 dots = half4(rg_dot.xy + rg_dot.zw, bs_dot.xy + bs_dot.zw) * blob.w;

    dots = dots * dots + dots;
    dots = dots * dots + dots;
    dots = dots * dots + dots;
    dots = dots * dots + dots;
    dots = dots * dots + dots;
    dots = dots * dots + dots;

    half4 parabolas = max(half4(half(1.0), half(1.0), half(1.0), half(0.9)) - dots, half4(0.0));
    parabolas -= parabolas.w;
    return max(parabolas, half4(0.0));
}

[shader("compute")]
[numthreads(8, 8, 1)]
void main(uint3 global_id : SV_DispatchThreadID)
{
    float x = float(global_id.x) / float(WIDTH) - 0.5;
    float y = float(global_id.y) / float(HEIGHT) - 0.5;
    half2 pos = half2(half(x), half(y));
    half4 result = half4(0.0);
    // Read the 16-bit push constants packed into 32-bit words to avoid requiring shaderInt16.
    uint num_blobs = registers.num_blobs_and_seed & 0xffff;
    half seed = half(unpackHalf2x16(registers.num_blobs_and_seed).y);
    int2 range = int2(int(uint(registers.range) << 16) >> 16, registers.range >> 16);
    half stride = seed * half(0.3);

    for (uint i = 0; i < num_blobs; i++)
    {
        half4 blob = blob_data[i];
        for (int y = -range.y; y <= range.y; y++)
            for (int x = -range.x; x <= range.x; x++)
                result += compute_blob(pos + stride * half2(half(x), half(y)), blob, seed);
    }

    o_results[global_id.xy] = float4(result);
}
