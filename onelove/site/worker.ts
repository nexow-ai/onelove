// One address for every link and share: 1love.wtf and the www addresses send people to onelove.wtf.
// ponytail: every request runs this script (free plan: 100,000 a day); a zone Redirect Rule does it without, if
// traffic grows.
const elsewhere = new Set(['1love.wtf', 'www.1love.wtf', 'www.onelove.wtf']);

export default {
  fetch(req: Request, env: { ASSETS: { fetch(req: Request): Promise<Response> } }) {
    const url = new URL(req.url);
    if (elsewhere.has(url.hostname)) {
      url.hostname = 'onelove.wtf';
      return Response.redirect(url.toString(), 301);
    }
    return env.ASSETS.fetch(req);
  },
};
