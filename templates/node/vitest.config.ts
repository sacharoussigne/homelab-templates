import { defineConfig } from "vitest/config";

// Les tests vivent à la racine (vite.config.ts pointe sur web/ pour le serveur de développement).
export default defineConfig({
  test: { include: ["test/**/*.test.ts"] },
});
