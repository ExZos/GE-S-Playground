class_name RegistryConfig

class Paths:
	const REGISTRY_KEYS: String = "res://core/registry/registry_keys.gd"
	const SCREENS_CATALOG: String = "res://features/screens/catalog"
	const PROJECTILES_CATALOG: String = "res://features/projectiles/catalog"
	const SKILLS_CATALOG: String = "res://features/skills/catalog"
	const PLAYERS_CATALOG: String = "res://features/player/catalog"
	const ENEMIES_CATALOG: String = "res://features/enemies/catalog"
	const WAVES_CATALOG: String = "res://features/encounters/waves/catalog"
	const ENCOUNTERS_CATALOG: String = "res://features/encounters/catalog"
	const VFX_CATALOG: String = "res://features/vfx/catalog"

class TargetExtensions:
	const RESOURCE_REGISTRY: String = ".tres"
	const SCENE_REGISTRY: String = ".tscn"

# Used by RegistryKeyGenerator
# Parent keys used as-is as auto-generated class names
# path and target_ext for letting the generator know where to scan for what files
const CATALOG_MANIFEST: Dictionary[String, Dictionary] = {
	"Screens": {
		"path": Paths.SCREENS_CATALOG,
		"target_ext": TargetExtensions.SCENE_REGISTRY
	},
	"Projectiles": {
		"path": Paths.PROJECTILES_CATALOG,
		"target_ext": TargetExtensions.RESOURCE_REGISTRY
	},
	"Skills": {
		"path": Paths.SKILLS_CATALOG,
		"target_ext": TargetExtensions.RESOURCE_REGISTRY
	},
	"Players": {
		"path": Paths.PLAYERS_CATALOG,
		"target_ext": TargetExtensions.RESOURCE_REGISTRY
	},
	"Enemies": {
		"path": Paths.ENEMIES_CATALOG,
		"target_ext": TargetExtensions.RESOURCE_REGISTRY
	},
	"Waves": {
		"path": Paths.WAVES_CATALOG,
		"target_ext": TargetExtensions.RESOURCE_REGISTRY
	},
	"Encounters": {
		"path": Paths.ENCOUNTERS_CATALOG,
		"target_ext": TargetExtensions.RESOURCE_REGISTRY
	},
	"VFX": {
		"path": Paths.VFX_CATALOG,
		"target_ext": TargetExtensions.SCENE_REGISTRY
	},
}
