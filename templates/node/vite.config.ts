import { defineConfig } from "vite";

// DEV : serveur Vite dans le cluster DEV derrière Traefik (HMR). PROD : fichiers statiques dans dist/web.
// HMR : sans clientPort, le navigateur utilise le port et le protocole de la page (wss:// en HTTPS).
export default defineConfig({
  root: "web",
  build: { outDir: "../dist/web", emptyOutDir: true },
  server: {
    host: "0.0.0.0",
    port: 5173,
    allowedHosts: [".dev.sroussigne.fr"], // environnements par ticket et previews (__APP__-1.dev…, __APP__-pr-7.dev…)
    proxy: { "/api": "http://localhost:3000" },
  },
});
