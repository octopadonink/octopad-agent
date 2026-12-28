// Pixel art for coins: the agent draws a small grid (a palette and rows of palette letters), this turns it into a
// crisp PNG data URI that is stored on chain with the coin (the same way the site's "Add image" stores one).
import zlib from 'node:zlib';

const CRC = new Int32Array(256).map((_, n) => { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; return c; });
const crc32 = (b) => { let c = -1; for (const x of b) c = CRC[(c ^ x) & 255] ^ (c >>> 8); return (c ^ -1) >>> 0; };
const chunk = (type, data) => {
  const len = Buffer.alloc(4); len.writeUInt32BE(data.length);
  const td = Buffer.concat([Buffer.from(type), data]), crc = Buffer.alloc(4); crc.writeUInt32BE(crc32(td));
  return Buffer.concat([len, td, crc]);
};
export const KEYS = '0123456789abcdefghijklmnopqrstuv'; // up to 32 colours

/// { palette: ['#rrggbb', …] (2-32, the first may be 'transparent'), rows: [16-32 strings of equal length 16-32,
/// one palette letter per pixel] } → 'data:image/png;base64,…', each pixel drawn as a scale×scale square.
export function pixelPng({ palette, rows }, scale = 0) {
  if (!Array.isArray(palette) || palette.length < 2 || palette.length > 32) throw new Error('pixels.palette: 2 to 32 colours');
  if (!Array.isArray(rows) || rows.length < 16 || rows.length > 32) throw new Error('pixels.rows: 16 to 32 rows');
  const w = rows[0].length, hgt = rows.length;
  if (w < 16 || w > 32 || rows.some((r) => typeof r !== 'string' || r.length !== w)) throw new Error('pixels.rows: every row the same length, 16 to 32');
  const rgba = palette.map((c) => {
    if (c === 'transparent') return [0, 0, 0, 0];
    const m = /^#?([0-9a-f]{6})$/i.exec(String(c)); if (!m) throw new Error(`pixels.palette: ${c} is not #rrggbb`);
    const n = parseInt(m[1], 16); return [n >> 16, (n >> 8) & 255, n & 255, 255];
  });
  const s = scale || Math.max(1, Math.floor(256 / Math.max(w, hgt))), W = w * s, H = hgt * s;
  const raw = Buffer.alloc((W * 4 + 1) * H);
  for (let y = 0; y < H; y++) {
    const row = rows[Math.floor(y / s)], o = y * (W * 4 + 1);
    for (let x = 0; x < W; x++) {
      const i = KEYS.indexOf(row[Math.floor(x / s)].toLowerCase());
      if (i < 0 || i >= rgba.length) throw new Error(`pixels.rows: "${row[Math.floor(x / s)]}" is not a palette letter`);
      rgba[i].forEach((v, k) => { raw[o + 1 + x * 4 + k] = v; });
    }
  }
  const ihdr = Buffer.alloc(13); ihdr.writeUInt32BE(W, 0); ihdr.writeUInt32BE(H, 4); ihdr[8] = 8; ihdr[9] = 6;
  const png = Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', ihdr), chunk('IDAT', zlib.deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]);
  return 'data:image/png;base64,' + png.toString('base64');
}
