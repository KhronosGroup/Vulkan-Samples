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

struct FSInput
{
    [[vk::location(0)]] half3 color;
    [[vk::location(1)]] half3 normal;
    [[vk::location(2)]] half3 delta_pos;
};

[shader("fragment")]
half4 main(FSInput input) : SV_Target0
{
    float3 normal_color = float3(input.normal) * 0.5 + 0.5;
    float4 color = float4(lerp(float3(input.color), normal_color, 0.3), 1.0);
    color.rgb -= 0.2 * frac(2.0 * float3(input.delta_pos));
    return half4(color);
}
