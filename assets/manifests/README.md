# Asset Manifests

The root assets/manifest.json file is the current seed manifest for original reference assets. It is not yet a complete production schema. RR-0005 must strengthen validation before production acceptance.

Every runtime asset should record stable ID/category, source path and hash, generator/tool/version, parameters/seed, output path/hash/format, units/axis/scale/bounds, named parts/materials/textures, creator/source/license, attribution, commercial and redistribution permissions, validator results, Godot import evidence, owner task and status.

Do not infer the license of generated outputs from the generator's software license. Rights that are unclear must be resolved before redistribution.
