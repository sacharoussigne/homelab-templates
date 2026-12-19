import { defineConfig } from "prisma/config";

// DATABASE_URL vient du secret homelab-db (fourni par la plateforme). Valeur factice pour « prisma generate »
// pendant la construction de l'image, qui n'a pas besoin de la base.
export default defineConfig({
  schema: "prisma/schema.prisma",
  migrations: { path: "prisma/migrations" },
  datasource: { url: process.env.DATABASE_URL ?? "postgresql://build@localhost:5432/build" },
});
