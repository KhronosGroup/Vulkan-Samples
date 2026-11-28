# Copyright (c) 2020-2026, Arm Limited and Contributors
#
# SPDX-License-Identifier: Apache-2.0
#
# Licensed under the Apache License, Version 2.0 the "License";
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

get_filename_component(FOLDER_NAME ${CMAKE_CURRENT_LIST_DIR} NAME)
get_filename_component(PARENT_DIR ${CMAKE_CURRENT_LIST_DIR} PATH)
get_filename_component(CATEGORY_NAME ${PARENT_DIR} NAME)

add_sample_with_tags(
    ID ${FOLDER_NAME}
    CATEGORY ${CATEGORY_NAME}
    AUTHOR "Hans-Kristian Arntzen"
    NAME "16-bit arithmetic"
    DESCRIPTION "Using VK_KHR_shader_float16_int8 to improve arithmetic throughput."
    SHADER_FILES_GLSL
        "16bit_arithmetic/glsl/visualize.vert"
        "16bit_arithmetic/glsl/visualize.frag"
        "16bit_arithmetic/glsl/compute_buffer.comp"
        "16bit_arithmetic/glsl/compute_buffer_fp16.comp"
        "16bit_arithmetic/glsl/compute_buffer_fp16_fallback.comp"
    SHADER_FILES_SLANG
        "16bit_arithmetic/slang/visualize.vert.slang"
        "16bit_arithmetic/slang/visualize.frag.slang"
        "16bit_arithmetic/slang/compute_buffer.comp.slang"
        "16bit_arithmetic/slang/compute_buffer_fp16.comp.slang"
        "16bit_arithmetic/slang/compute_buffer_fp16_fallback.comp.slang"
    )