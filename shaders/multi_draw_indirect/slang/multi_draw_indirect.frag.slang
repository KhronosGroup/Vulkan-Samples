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

struct FSInput
{
	float4 pos : SV_POSITION;
	[[vk::location(1)]] float2 in_uv : TEXCOORD0;
	[[vk::location(2)]] nointerpolation uint in_texture_index : TEXCOORD1;
};

[[vk::binding(1, 0)]]
Sampler2D textures[225];

[shader("fragment")]
float4 main(FSInput input) : SV_TARGET
{
	float4 o_color = textures[input.in_texture_index].Sample(input.in_uv);
	o_color.rgb *= 1.5;
	return o_color;
}
