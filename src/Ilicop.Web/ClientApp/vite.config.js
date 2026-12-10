import { defineConfig, lazyPlugins } from "vite-plus";
import react from "@vitejs/plugin-react";

export default defineConfig({
  lint: {
    plugins: ["unicorn", "typescript", "oxc", "react", "jsx-a11y", "import"],
    categories: { correctness: "error" },
    jsPlugins: [{ name: "vite-plus", specifier: "vite-plus/oxlint-plugin" }],
    rules: {
      "vite-plus/prefer-vite-plus-imports": "error",
      "no-unneeded-ternary": "error",
      "no-else-return": "error",
      "react/jsx-no-useless-fragment": "error",
      "unicorn/no-useless-undefined": "error",
      // shortcut: known findings, not quick wins, relevant once React Compiler is used
      "react/purity": "warn",
      "react/set-state-in-effect": "warn",
    },
    ignorePatterns: ["build/**"],
  },
  fmt: {
    printWidth: 120,
    sortPackageJson: false,
    ignorePatterns: ["build/**"],
  },
  build: {
    outDir: "build",
  },
  plugins: lazyPlugins(() => [react()]),
  server: {
    port: 3000,
  },
  test: {
    globals: true,
    environment: "jsdom",
    css: true,
    coverage: {
      reporter: ["text", "json", "html"],
      include: ["src/**/*"],
      exclude: [],
    },
  },
});
