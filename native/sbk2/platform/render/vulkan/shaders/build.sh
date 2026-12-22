#!/bin/sh
# Compile the shaders here to SPIR-V and write them into ../rdr_vk_spv.h, which is
# kept with the source: building the game needs no shader compiler. Run it after
# editing a shader (glslangValidator, from glslang or the Vulkan SDK).
set -e
cd "$(dirname "$0")"
for s in draw.vert draw.frag blit.vert blit.frag blit_turned.vert; do
  n=k_$(echo $s | tr . _)
  glslangValidator -V --target-env vulkan1.0 --vn $n -o $s.h $s >/dev/null
done
{
  echo "/* rdr_vk_spv.h: SPIR-V of shaders/draw.* and blit*.*, written by"
  echo " * shaders/build.sh: do not edit. */"
  for s in draw.vert draw.frag blit.vert blit.frag blit_turned.vert; do
    sed -n '/^const uint32_t/,$p' $s.h | sed 's/^const/static const/'
  done
} > ../rdr_vk_spv.h
rm -f *.h
