/* Copyright (c) 2019-2026, Arm Limited and Contributors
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

#pragma once

#include "buffer_pool.h"
#include "common/glm_common.h"
#include "rendering/subpass.h"
#include "scene_graph/scene.h"

// This value is per type of light that we feed into the shader
#define MAX_DEFERRED_LIGHT_COUNT 48

namespace vkb
{
namespace core
{
template <vkb::BindingType bindingType>
class CommandBuffer;
using CommandBufferC = CommandBuffer<vkb::BindingType::C>;
}        // namespace core

namespace sg
{
class Camera;
class Light;
class Scene;
}        // namespace sg

/**
 * @brief Light uniform structure for lighting shader
 * Inverse view projection matrix and inverse resolution vector are used
 * in lighting pass to reconstruct position from depth and frag coord
 */
struct alignas(16) LightUniform
{
	glm::mat4 inv_view_proj;
	glm::vec2 inv_resolution;
};

struct alignas(16) DeferredLights
{
	vkb::rendering::Light directional_lights[MAX_DEFERRED_LIGHT_COUNT];
	vkb::rendering::Light point_lights[MAX_DEFERRED_LIGHT_COUNT];
	vkb::rendering::Light spot_lights[MAX_DEFERRED_LIGHT_COUNT];
};

/**
 * @brief Lighting pass of Deferred Rendering
 */
class LightingSubpass : public vkb::rendering::SubpassC
{
  public:
	LightingSubpass(vkb::rendering::RenderContextC &render_context,
	                vkb::core::ShaderSource       &&vertex_shader,
	                vkb::core::ShaderSource       &&fragment_shader,
	                sg::Camera                     &camera,
	                vkb::scene_graph::SceneC       &scene);

	virtual void prepare() override;

	void draw(vkb::core::CommandBufferC &command_buffer) override;

  private:
	sg::Camera &camera;

	vkb::scene_graph::SceneC &scene;

	vkb::core::ShaderVariant lighting_variant;
};

}        // namespace vkb
