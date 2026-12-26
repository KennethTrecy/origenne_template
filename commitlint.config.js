module.exports = {
	"extends": [ "@commitlint/config-conventional" ],
	"rules": {
		"body-case": [ 2, "always", "sentence-case" ],
		"body-max-line-length": [ 1, "always", 72 ],
		"signed-off-by": [ 1, "never", "" ],
		"type-enum": [
			2,
			"always",
			[
				"feat",
				"fix",
				"dprct",
				"remove",
				"perf",
				"refactor",
				"docs",
				"style",
				"config",
				"build",
				"test",
				"ci",
				"dx",
				"security",
				"revert",
				"internal",
				"chore",
				// This will not be included in the change log.
				"release"
			]
		],
		"type-max-length": [ 2, "never", 8 ]
	}
};
