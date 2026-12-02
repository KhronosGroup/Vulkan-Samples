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

struct ModelInformation
{
	float x;
	float y;
	float z;
	float r;
	uint  texture_index;
	uint  firstIndex;
	uint  indexCount;
	uint  _pad;
};

struct VkDrawIndexedIndirectCommand
{
	uint indexCount;
	uint instanceCount;
	uint firstIndex;
	int  vertexOffset;
	uint firstInstance;
};

[[vk::binding(0, 0)]]
StructuredBuffer<ModelInformation> model_buffer;

struct GlobalUniform
{
	float4x4 view;
	float4x4 proj;
	float4x4 proj_view;
	uint     model_count;
};

[[vk::binding(2, 0)]]
ConstantBuffer<GlobalUniform> global_uniform;

struct Addresses
{
	VkDrawIndexedIndirectCommand *command_buffer;
};

[[vk::binding(4, 0)]]
StructuredBuffer<Addresses> addresses;

// See "VisibilityTester" in the C++ code for explanation
bool check_is_visible(float4x4 mat, float3 origin, float radius)
{
	uint plane_index = 0;
	for (uint i = 0; i < 3; ++i)
	{
		for (uint j = 0; j < 2; ++j, ++plane_index)
		{
			if (plane_index == 2 || plane_index == 3)
			{
				continue;
			}
			const float sign  = (j > 0) ? 1.f : -1.f;
			float4      plane = float4(0, 0, 0, 0);
			for (uint k = 0; k < 4; ++k)
			{
				plane[k] = mat[3][k] + sign * mat[i][k];
			}
			plane.xyzw /= sqrt(dot(plane.xyz, plane.xyz));
			if (dot(origin, plane.xyz) + plane.w + radius < 0)
			{
				return false;
			}
		}
	}
	return true;
}

[shader("compute")]
[numthreads(64, 1, 1)]
void main(uint3 globalInvocationID : SV_DispatchThreadID)
{
	uint id = globalInvocationID.x;
	if (id >= global_uniform.model_count)
	{
		return;
	}
	ModelInformation model      = model_buffer[id];
	bool             is_visible = check_is_visible(global_uniform.proj_view, float3(model.x, model.y, model.z), model.r);

	addresses[0].command_buffer[id].instanceCount = is_visible ? 1 : 0;
}
