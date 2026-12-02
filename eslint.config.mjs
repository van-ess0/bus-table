// ESLint for the shared JavaScript. It is ES5, because Sailfish OS runs Qt 5.6.

// QML's ".pragma" and ".import" lines are not JavaScript: rewrite them, line by line.
const qml = {
    preprocess(text) {
        return [
            text
                .replace(/^\.pragma library$/gm, "")
                .replace(/^\.import\s+.+?\s+as\s+(\w+)$/gm, "var $1 = null;"),
        ];
    },
    postprocess(messages) {
        return messages.flat();
    },
    supportsAutofix: false,
};

const rules = {
    "array-callback-return": "error",
    "consistent-return": "off",
    eqeqeq: "error",
    "no-cond-assign": "error",
    "no-constant-condition": "error",
    "no-dupe-keys": "error",
    "no-empty": "error",
    "no-eval": "error",
    "no-implied-eval": "error",
    "no-new-func": "error",
    "no-redeclare": "error",
    "no-self-compare": "error",
    "no-shadow-restricted-names": "error",
    "no-sparse-arrays": "error",
    "no-undef": "error",
    "no-unreachable": "error",
    "no-unsafe-finally": "error",
    // Top level names are the exports of a QML library, so only locals are checked.
    "no-unused-vars": ["error", { vars: "local", args: "none", caughtErrors: "none" }],
    "use-isnan": "error",
    "valid-typeof": "error",
};

const readonly = (names) => Object.fromEntries(names.map((name) => [name, "readonly"]));

export default [
    { ignores: ["build/**", "dist/**", "coverage/**"] },
    {
        files: ["core/**/*.js", "drivers/**/*.js", "tests/fixtures_index.js"],
        plugins: { qml: { processors: { js: qml } } },
        processor: "qml/js",
        languageOptions: {
            ecmaVersion: 5,
            sourceType: "script",
            globals: readonly(["console", "XMLHttpRequest", "JSON"]),
        },
        rules,
    },
    {
        files: ["**/*.mjs"],
        languageOptions: {
            ecmaVersion: "latest",
            sourceType: "module",
            globals: readonly(["console", "process", "globalThis", "URL"]),
        },
        rules,
    },
];
