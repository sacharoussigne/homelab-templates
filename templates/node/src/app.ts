import Fastify from "fastify";

// Compteur injectable : PostgreSQL en vrai, faux compteur en test.
export interface Counter {
  increment(): Promise<number>;
}

export function buildApp(counter: Counter) {
  const app = Fastify({ logger: true });

  app.get("/api/health", async () => ({ status: "ok" }));

  app.get("/api/hello", async () => {
    const count = await counter.increment();
    return { message: "Bonjour depuis __APP__", count };
  });

  return app;
}
