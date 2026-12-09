import { defineConfig, lazyPlugins } from "vite-plus";
import react from "@vitejs/plugin-react";

export default defineConfig({
  lint: {
    plugins: ["react", "jsx-a11y", "import"],
    jsPlugins: [{ name: "vite-plus", specifier: "vite-plus/oxlint-plugin" }],
    rules: {
      "vite-plus/prefer-vite-plus-imports": "error",
      "react/no-children-prop": "error",
      "jsx-a11y/no-static-element-interactions": "error",
      "jsx-a11y/click-events-have-key-events": "error",
      "no-unneeded-ternary": "error",
      "no-else-return": "error",
      "react/jsx-no-useless-fragment": "error",
      "unicorn/no-useless-undefined": "error",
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
