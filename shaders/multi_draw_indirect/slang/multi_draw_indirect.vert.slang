/* Copyright (c) 2021-2026 Holochip Corporation
 * Copyright (c) 2026, Sascha Willems
 *
 * SPDX-License-Identifier: Apache-2.0
 *
 * Licensed under the Apache License, Version 2.0 the "License";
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
	[[vk::location(0)]] float3 position : POSITION0;
	[[vk::location(1)]] float2 uv : TEXCOORD0;
	[[vk::location(2)]] float3 sphere_center : POSITION1;
	[[vk::location(3)]] float sphere_radius : TEXCOORD1;
	[[vk::location(4)]] uint texture_index : TEXCOORD2;
};

struct GlobalUniform
{
	float4x4 view;
	float4x4 proj;
	float4x4 proj_view;
	uint model_count;
};

[[vk::binding(2, 0)]]
ConstantBuffer<GlobalUniform> global_uniform;

struct VSOutput
{
	float4 pos : SV_POSITION;
	[[vk::location(1)]] float2 o_uv : TEXCOORD0;
	[[vk::location(2)]] nointerpolation uint o_texture_index : TEXCOORD1;
};

[shader("vertex")]
VSOutput main(VSInput input)
{
	VSOutput output;
	output.o_uv            = input.uv;
	output.pos             = mul(global_uniform.proj, mul(global_uniform.view, float4(input.position, 1.0)));
	output.o_texture_index = input.texture_index;
	return output;
}
