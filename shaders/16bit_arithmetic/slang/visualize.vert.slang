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

struct VertexOutput
{
    float4 position : SV_Position;
    [[vk::location(0)]] float2 uv : TEXCOORD0;
};

[shader("vertex")]
VertexOutput main(uint vertex_index : SV_VulkanVertexID)
{
    VertexOutput output;
    if (vertex_index == 0)
        output.position = float4(-1.0, -1.0, 0.0, 1.0);
    else if (vertex_index == 1)
        output.position = float4(-1.0, 3.0, 0.0, 1.0);
    else
        output.position = float4(3.0, -1.0, 0.0, 1.0);
    output.uv = output.position.xy * 0.5 + 0.5;
    return output;
}
