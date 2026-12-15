extends GutTest


func test_reads_the_level_id_from_the_arguments() -> void:
	assert_eq(LevelApi.parse_level_id(["--verbose", "--matfab-level=bit_01"]), &"bit_01")


func test_no_level_argument_means_the_normal_game() -> void:
	assert_eq(LevelApi.parse_level_id(["--verbose"]), &"")
	assert_false(LevelApi.is_embedded())
