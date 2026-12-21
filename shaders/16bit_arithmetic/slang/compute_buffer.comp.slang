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

// Unpack the stored half floats without requiring 16-bit arithmetic.
[[vk::binding(0, 0)]] StructuredBuffer<uint2> blob_data;
[[vk::binding(1, 0)]] [[vk::image_format("rgba16f")]] RWTexture2D<float4> o_results;

struct Registers
{
    uint num_blobs;
    float seed;
    int2 range;
};
[[vk::push_constant]] Registers registers;

float4 compute_blob(float2 pos, float4 blob, float seed)
{
    float2 offset = pos - blob.xy;
    float2 s_offset = offset * (1.1 + seed);
    float2 r_offset = offset * 0.95;
    float2 g_offset = offset * 1.0;
    float2 b_offset = offset * 1.05;

    float r_dot = dot(r_offset, r_offset);
    float g_dot = dot(g_offset, g_offset);
    float b_dot = dot(b_offset, b_offset);
    float s_dot = dot(s_offset, s_offset);
    float4 dots = float4(r_dot, g_dot, b_dot, s_dot) * blob.w;

    dots = dots * dots + dots;
    dots = dots * dots + dots;
    dots = dots * dots + dots;
    dots = dots * dots + dots;
    dots = dots * dots + dots;
    dots = dots * dots + dots;

    float4 parabolas = max(float4(1.0, 1.0, 1.0, 0.9) - dots, float4(0.0));
    parabolas -= parabolas.w;
    return max(parabolas, float4(0.0));
}

[shader("compute")]
[numthreads(8, 8, 1)]
void main(uint3 global_id : SV_DispatchThreadID)
{
    float x = float(global_id.x) / float(WIDTH) - 0.5;
    float y = float(global_id.y) / float(HEIGHT) - 0.5;
    float2 pos = float2(x, y);
    float4 result = float4(0.0);
    float seed = registers.seed;
    int2 range = registers.range;
    float stride = seed * 0.3;

    for (uint i = 0; i < registers.num_blobs; i++)
    {
        uint2 packed_blob = blob_data[i];
        float4 blob = float4(unpackHalf2x16(packed_blob.x), unpackHalf2x16(packed_blob.y));
        for (int y = -range.y; y <= range.y; y++)
            for (int x = -range.x; x <= range.x; x++)
                result += compute_blob(pos + stride * float2(x, y), blob, seed);
    }

    o_results[global_id.xy] = result;
}
