import { ImageResponse } from "@vercel/og";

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

export default function handler(req) {
  const { searchParams } = new URL(req.url);
  const cParam = searchParams.get("c");
  const duel = decodeChallenge(cParam);

  const challenger = duel && duel.n ? String(duel.n).slice(0, 24) : null;
  const kmText = duel && typeof duel.km === "number"
    ? `${Number(duel.km).toLocaleString("en-US")} km`
    : null;

  const headline = kmText
    ? `Can you beat ${kmText} in 5 rounds?`
    : "Everything you think comes from A comes from B.";

  const badgeText = kmText
    ? `1v1 MAP DUEL CHALLENGE${challenger ? " · VS " + challenger.toUpperCase() : ""}`
    : "5-ROUND GLOBAL PLOT-TWIST MAP GAME";

  return new ImageResponse(
    {
      type: "div",
      props: {
        style: {
          width: "1200px",
          height: "630px",
          display: "flex",
          flexDirection: "column",
          justifyContent: "space-between",
          padding: "56px 68px",
          background: "linear-gradient(135deg, #162040 0%, #0b1020 58%, #070910 100%)",
          color: "#ffffff",
          border: "6px solid #c4f82a",
          fontFamily: "sans-serif"
        },
        children: [
          {
            type: "div",
            props: {
              style: {
                display: "flex",
                alignItems: "center",
                alignSelf: "flex-start",
                backgroundColor: "#c4f82a",
                color: "#090b10",
                padding: "10px 24px",
                borderRadius: "999px",
                fontSize: "24px",
                fontWeight: 900
              },
              children: badgeText
            }
          },
          {
            type: "div",
            props: {
              style: { display: "flex", flexDirection: "column", gap: "14px" },
              children: [
                {
                  type: "div",
                  props: {
                    style: { display: "flex", fontSize: "92px", fontWeight: 900, letterSpacing: "-2px" },
                    children: [
                      { type: "span", props: { style: { color: "#ffffff" }, children: "NoWay" } },
                      { type: "span", props: { style: { color: "#c4f82a" }, children: "Where?" } }
                    ]
                  }
                },
                {
                  type: "div",
                  props: {
                    style: { fontSize: "42px", fontWeight: 800, color: "#e2e8f0" },
                    children: headline
                  }
                }
              ]
            }
          },
          {
            type: "div",
            props: {
              style: {
                display: "flex",
                justifyContent: "space-between",
                alignItems: "center",
                fontSize: "28px",
                fontWeight: 800,
                color: "#c4f82a"
              },
              children: [
                "233 Countries · Zero App Install · Free",
                "nowaywhere.vercel.app · @playnowaywhere"
              ]
            }
          }
        ]
      }
    },
    {
      width: 1200,
      height: 630,
      headers: {
        "Cache-Control": "public, max-age=86400, s-maxage=86400"
      }
    }
  );
}
