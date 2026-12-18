export const config = {
  runtime: "edge"
};

function decodeChallenge(raw) {
  if (!raw) return null;
  try {
    const b64 = raw.replace(/-/g, "+").replace(/_/g, "/");
    const padded = b64 + "===".slice((b64.length + 3) % 4);
    const jsonStr = decodeURIComponent(escape(atob(padded)));
    return JSON.parse(jsonStr);
  } catch (e) {
    return null;
  }
}

function escHtml(str) {
  return String(str || "")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

export default function handler(req) {
  const url = new URL(req.url);
  const c = url.searchParams.get("c") || "";
  const duel = decodeChallenge(c);
  const origin = url.origin;

  const kmLabel = duel && typeof duel.km === "number"
    ? `${Number(duel.km).toLocaleString("en-US")} km`
    : "my 5-round score";

  const title = `⚔️ NoWayWhere? 1v1 Duel — Can you beat ${kmLabel}?`;
  const desc = "Same 5 plot-twist clues on a 233-country world map. Tap to play the exact same set!";
  const ogImg = c ? `${origin}/api/og?c=${encodeURIComponent(c)}` : `${origin}/og-card.png`;
  const playTarget = c ? `${origin}/?c=${encodeURIComponent(c)}` : `${origin}/`;

  const html = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <title>${escHtml(title)}</title>
  <meta name="description" content="${escHtml(desc)}" />
  <meta property="og:type" content="website" />
  <meta property="og:title" content="${escHtml(title)}" />
  <meta property="og:description" content="${escHtml(desc)}" />
  <meta property="og:image" content="${escHtml(ogImg)}" />
  <meta property="og:image:width" content="1200" />
  <meta property="og:image:height" content="630" />
  <meta name="twitter:card" content="summary_large_image" />
  <meta name="twitter:site" content="@playnowaywhere" />
  <meta name="twitter:title" content="${escHtml(title)}" />
  <meta name="twitter:description" content="${escHtml(desc)}" />
  <meta name="twitter:image" content="${escHtml(ogImg)}" />
  <meta http-equiv="refresh" content="0;url=${escHtml(playTarget)}" />
  <script>window.location.replace(${JSON.stringify(playTarget)});</script>
</head>
<body style="background:#090b10;color:#c4f82a;font-family:sans-serif;display:flex;align-items:center;justify-content:center;height:100vh;margin:0;">
  <a href="${escHtml(playTarget)}" style="color:#c4f82a;font-weight:800;text-decoration:none;">Launching NoWayWhere? 1v1 Duel →</a>
</body>
</html>`;

  return new Response(html, {
    status: 200,
    headers: {
      "Content-Type": "text/html; charset=utf-8",
      "Cache-Control": "public, max-age=300"
    }
  });
}
