const res = await fetch("/api/hello");
const data: { message: string; count: number } = await res.json();
document.querySelector("#message")!.textContent = data.message;
document.querySelector("#compteur")!.textContent = String(data.count);
