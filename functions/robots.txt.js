// A Function because a static robots.txt can't differ by hostname, and every
// branch deploys the same files. Keep in step with public/_headers.
//
// Off production, Google and Bing may crawl on purpose: they have to fetch a
// page to see its noindex, and can index a blocked URL they find a link to.
// Every other crawler is turned away, LLM ones included.
const PRODUCTION =
  "User-agent: *\nAllow: /\n\nSitemap: https://jenniferbazar.com/sitemap.xml\n";
const ELSEWHERE =
  "User-agent: Googlebot\nUser-agent: Bingbot\nAllow: /\n\nUser-agent: *\nDisallow: /\n";

export const onRequestGet = ({ request }) =>
  new Response(new URL(request.url).hostname === "jenniferbazar.com" ? PRODUCTION : ELSEWHERE, {
    headers: {
      "Content-Type": "text/plain; charset=utf-8",
      // Cloudflare otherwise caches robots.txt, and serves the old one after a deploy.
      "Cache-Control": "no-store",
    },
  });
