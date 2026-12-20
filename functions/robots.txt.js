// A Function because a static robots.txt can't differ by hostname, and every
// branch deploys the same files. Any host but production is closed to crawlers.
// Keep in step with public/_headers.
export const onRequestGet = ({ request }) => {
  const isProduction = new URL(request.url).hostname === "jenniferbazar.com";
  return new Response(`User-agent: *\n${isProduction ? "Allow" : "Disallow"}: /\n`, {
    headers: { "Content-Type": "text/plain; charset=utf-8" },
  });
};
