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

struct VSInput
{
    [[vk::location(0)]] float3 position;
    [[vk::location(1)]] float3 normal;
};

struct VSOutput
{
    float4 position : SV_Position;
    [[vk::location(0)]] half3 vertex_color;
    [[vk::location(1)]] half3 normal;
    [[vk::location(2)]] half3 delta_pos;
};

struct GlobalUniform
{
    column_major float4x4 model;
    column_major float4x4 view_proj;
    float3 camera_position;
};
[[vk::binding(1, 0)]] ConstantBuffer<GlobalUniform> global_uniform;

struct PBRMaterialUniform
{
    float4 base_color_factor;
    float metallic_factor;
    float roughness_factor;
};
[[vk::push_constant]] PBRMaterialUniform pbr_material_uniform;

struct Light
{
    float4 position;
    float4 color;
    float4 direction;
    float2 info;
};

struct LightsInfo
{
    Light directional_lights[48];
    Light point_lights[48];
    Light spot_lights[48];
};
[[vk::binding(4, 0)]] ConstantBuffer<LightsInfo> lights_info;

[[vk::constant_id(0)]] const uint DIRECTIONAL_LIGHT_COUNT = 0U;

[shader("vertex")]
VSOutput main(VSInput input)
{
    VSOutput output;
    float4 pos = mul(global_uniform.model, float4(input.position, 1.0));
    float3 normal = mul(float3x3(global_uniform.model), input.normal);
    output.position = mul(global_uniform.view_proj, pos);

    float3 light_contribution = float3(0.0);
    for (uint i = 0U; i < DIRECTIONAL_LIGHT_COUNT; ++i)
    {
        Light light = lights_info.directional_lights[i];
        float3 world_to_light = normalize(-light.direction.xyz);
        float ndotl = clamp(dot(normal, world_to_light), 0.0, 1.0);
        light_contribution += ndotl * light.color.w * light.color.rgb;
    }

    light_contribution += float3(0.2);
    light_contribution *= pbr_material_uniform.base_color_factor.rgb;
    output.vertex_color = half3(light_contribution);
    output.normal = half3(normal);
    output.delta_pos = half3(pos.xyz - global_uniform.camera_position);
    return output;
}
