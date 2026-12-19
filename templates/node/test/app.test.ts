import { describe, expect, it } from "vitest";
import { buildApp } from "../src/app.js";

describe("API", () => {
  it("compte les visites", async () => {
    let n = 0;
    const app = buildApp({ increment: async () => ++n });
    const r1 = await app.inject({ method: "GET", url: "/api/hello" });
    const r2 = await app.inject({ method: "GET", url: "/api/hello" });
    expect(r1.json()).toEqual({ message: "Bonjour depuis __APP__", count: 1 });
    expect(r2.json().count).toBe(2);
  });

  it("répond au contrôle de santé", async () => {
    const app = buildApp({ increment: async () => 0 });
    const r = await app.inject({ method: "GET", url: "/api/health" });
    expect(r.statusCode).toBe(200);
  });
});
