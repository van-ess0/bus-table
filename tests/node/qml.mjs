// Loads the app's QML JavaScript libraries into Node, so that V8 can measure their coverage.
// The rewrite keeps every character offset, which keeps the coverage report accurate.
import { readFileSync } from "node:fs";
import { createRequire, registerHooks } from "node:module";
import { fileURLToPath } from "node:url";

const root = new URL("../../", import.meta.url);
const sources = ["core/", "drivers/", "tests/fixtures_index.js"].map((p) => new URL(p, root).href);
const imports = [];

// Stands in for the QML modules that the libraries import.
export const modules = { "QtQuick.LocalStorage": { LocalStorage: null } };

globalThis.__q = (index) => imports[index]();

function register(load) {
    return imports.push(load) - 1;
}

function rewrite(source, url) {
    const require = createRequire(url);
    const body = source
        .replace(/^\.pragma library$/gm, (line) => " ".repeat(line.length))
        .replace(/^\.import\s+(?:"([^"]+)"|([\w.]+)\s+[\d.]+)\s+as\s+(\w+)$/gm, (line, file, module, name) => {
            const index = register(file ? () => require(`./${file}`) : () => modules[module]);
            const statement = `var ${name}=__q(${index})`;
            if (statement.length > line.length) throw new Error(`cannot rewrite: ${line}`);
            return statement.padEnd(line.length);
        });
    const names = [...source.matchAll(/^(?:var|function)\s+(\w+)/gm)].map((match) => match[1]);
    const exports = names.map((n) => `get ${n}(){return ${n}},set ${n}(v){${n}=v}`).join(",");
    return `${body}\nmodule.exports={${exports}};\n`;
}

registerHooks({
    load(url, context, nextLoad) {
        if (!url.endsWith(".js") || !sources.some((prefix) => url.startsWith(prefix)))
            return nextLoad(url, context);
        const source = readFileSync(fileURLToPath(url), "utf8");
        return { format: "commonjs", source: rewrite(source, url), shortCircuit: true };
    },
});

const require = createRequire(root);

export function load(path) {
    return require(fileURLToPath(new URL(path, root)));
}
