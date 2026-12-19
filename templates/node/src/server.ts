import fastifyStatic from "@fastify/static";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "./generated/prisma/client.js";
import { buildApp } from "./app.js";

const prisma = new PrismaClient({
  adapter: new PrismaPg({ connectionString: process.env.DATABASE_URL }),
});

const app = buildApp({
  async increment() {
    await prisma.visit.create({ data: {} });
    return prisma.visit.count();
  },
});

// En image finale, la page web compilée est servie par l'API (en DEV, c'est Vite).
if (process.env.STATIC_DIR) {
  await app.register(fastifyStatic, { root: process.env.STATIC_DIR, prefix: "/" });
}

await app.listen({ host: "0.0.0.0", port: 3000 });
