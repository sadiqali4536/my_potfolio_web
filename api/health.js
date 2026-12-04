module.exports = function handler(_req, res) {
  const configured = Boolean((process.env.IMAGEKIT_PRIVATE_KEY || '').trim());
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.status(200).json({
    ok: true,
    service: 'portfolio-imagekit-vercel',
    urlEndpoint:
      process.env.IMAGEKIT_URL_ENDPOINT || 'https://ik.imagekit.io/ymugeqxzm',
    imageKitConfigured: configured,
  });
};
