/* AST Network V3.4 - Lightweight Pure-JS QR Code Generator (Byte mode, ECC L, V1-V4)
 * Generates crisp inline SVG QR codes offline with zero external dependencies.
 */
(() => {
  // GF(256) with primitive poly 0x11D
  const EXP = new Uint8Array(512);
  const LOG = new Uint8Array(256);
  let x = 1;
  for (let i = 0; i < 255; i++) {
    EXP[i] = x;
    LOG[x] = i;
    x <<= 1;
    if (x & 0x100) x ^= 0x11d;
  }
  for (let i = 255; i < 512; i++) EXP[i] = EXP[i - 255];

  const gfMul = (a, b) => (a && b ? EXP[LOG[a] + LOG[b]] : 0);

  function polyMul(p, q) {
    const res = new Uint8Array(p.length + q.length - 1);
    for (let i = 0; i < p.length; i++) {
      for (let j = 0; j < q.length; j++) {
        res[i + j] ^= gfMul(p[i], q[j]);
      }
    }
    return res;
  }

  function rsGenerator(deg) {
    let g = new Uint8Array([1]);
    for (let i = 0; i < deg; i++) {
      g = polyMul(g, new Uint8Array([1, EXP[i]]));
    }
    return g;
  }

  function rsRemainder(data, ecLen) {
    const gen = rsGenerator(ecLen);
    const res = new Uint8Array(data.length + ecLen);
    res.set(data);
    for (let i = 0; i < data.length; i++) {
      const factor = res[i];
      if (factor !== 0) {
        for (let j = 0; j < gen.length; j++) {
          res[i + j] ^= gfMul(gen[j], factor);
        }
      }
    }
    return res.slice(data.length);
  }

  // Version table for ECC Level L (single block for V1-V4)
  const VERSIONS = [
    null,
    { ver: 1, size: 21, dataCw: 19, ecCw: 7, align: [] },
    { ver: 2, size: 25, dataCw: 34, ecCw: 10, align: [18] },
    { ver: 3, size: 29, dataCw: 55, ecCw: 15, align: [22] },
    { ver: 4, size: 33, dataCw: 80, ecCw: 20, align: [26] }
  ];

  // Format info for ECC L (01) + mask 0..7, precomputed BCH(15,5) ^ 0x5412
  const FORMAT_L = [0x77c4, 0x72f3, 0x7daa, 0x789d, 0x662f, 0x6318, 0x6c41, 0x6976];

  function pickVersion(byteLen) {
    for (let v = 1; v <= 4; v++) {
      const cap = VERSIONS[v].dataCw - 2; // 4-bit mode + 8-bit len + 4-bit term <= 2 bytes
      if (byteLen <= cap) return VERSIONS[v];
    }
    throw new Error("QR payload too long (max 78 bytes)");
  }

  function encodeData(bytes, info) {
    const bits = [];
    const pushBits = (val, n) => {
      for (let i = n - 1; i >= 0; i--) bits.push((val >>> i) & 1);
    };
    pushBits(0b0100, 4); // byte mode
    pushBits(bytes.length, 8);
    for (const b of bytes) pushBits(b, 8);

    const maxBits = info.dataCw * 8;
    const termLen = Math.min(4, maxBits - bits.length);
    pushBits(0, termLen);
    while (bits.length % 8 !== 0) bits.push(0);

    const data = new Uint8Array(info.dataCw);
    for (let i = 0; i < bits.length; i += 8) {
      let byte = 0;
      for (let b = 0; b < 8; b++) byte = (byte << 1) | bits[i + b];
      data[i / 8] = byte;
    }
    const pads = [0xec, 0x11];
    for (let i = bits.length / 8, p = 0; i < info.dataCw; i++, p++) {
      data[i] = pads[p % 2];
    }

    const ec = rsRemainder(data, info.ecCw);
    const full = new Uint8Array(data.length + ec.length);
    full.set(data);
    full.set(ec, data.length);
    return full;
  }

  function buildMatrix(text) {
    const bytes = new TextEncoder().encode(String(text));
    const info = pickVersion(bytes.length);
    const size = info.size;
    const mat = Array.from({ length: size }, () => new Int8Array(size)); // 0=unset, 1=dark, -1=light
    const reserved = Array.from({ length: size }, () => new Uint8Array(size));

    const setMod = (r, c, dark, isFunc = true) => {
      if (r < 0 || c < 0 || r >= size || c >= size) return;
      mat[r][c] = dark ? 1 : -1;
      if (isFunc) reserved[r][c] = 1;
    };

    const drawFinder = (r0, c0) => {
      for (let dr = -1; dr <= 7; dr++) {
        for (let dc = -1; dc <= 7; dc++) {
          const r = r0 + dr;
          const c = c0 + dc;
          if (r < 0 || c < 0 || r >= size || c >= size) continue;
          const inOuter = dr >= 0 && dr <= 6 && dc >= 0 && dc <= 6;
          const dark =
            inOuter &&
            (dr === 0 || dr === 6 || dc === 0 || dc === 6 || (dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4));
          setMod(r, c, dark, true);
        }
      }
    };

    const drawAlign = (r0, c0) => {
      for (let dr = -2; dr <= 2; dr++) {
        for (let dc = -2; dc <= 2; dc++) {
          const dark = Math.max(Math.abs(dr), Math.abs(dc)) !== 1;
          setMod(r0 + dr, c0 + dc, dark, true);
        }
      }
    };

    drawFinder(0, 0);
    drawFinder(0, size - 7);
    drawFinder(size - 7, 0);

    for (let i = 8; i < size - 8; i++) {
      setMod(6, i, i % 2 === 0, true);
      setMod(i, 6, i % 2 === 0, true);
    }

    for (const ac of info.align) {
      drawAlign(ac, ac);
    }

    // Dark module
    setMod(size - 8, 8, true, true);

    // Reserve format info bits
    for (let i = 0; i < 9; i++) {
      reserved[8][i] = 1;
      reserved[i][8] = 1;
    }
    for (let i = 0; i < 8; i++) {
      reserved[8][size - 1 - i] = 1;
      reserved[size - 1 - i][8] = 1;
    }

    // Place data bits (mask 0: (r + c) % 2 === 0)
    const codewords = encodeData(bytes, info);
    let bitIdx = 0;
    const totalBits = codewords.length * 8;
    const mask = 0;

    for (let right = size - 1; right >= 1; right -= 2) {
      if (right === 6) right = 5;
      for (let vert = 0; vert < size; vert++) {
        for (let j = 0; j < 2; j++) {
          const c = right - j;
          const upward = ((right + 1) & 2) === 0;
          const r = upward ? size - 1 - vert : vert;
          if (!reserved[r][c]) {
            let dark = false;
            if (bitIdx < totalBits) {
              dark = ((codewords[bitIdx >>> 3] >>> (7 - (bitIdx & 7))) & 1) === 1;
              bitIdx++;
            }
            if ((r + c) % 2 === 0) dark = !dark;
            mat[r][c] = dark ? 1 : -1;
          }
        }
      }
    }

    // Write format info
    const fmt = FORMAT_L[mask];
    for (let i = 0; i <= 5; i++) setMod(8, i, ((fmt >>> i) & 1) === 1, true);
    setMod(8, 7, ((fmt >>> 6) & 1) === 1, true);
    setMod(8, 8, ((fmt >>> 7) & 1) === 1, true);
    setMod(7, 8, ((fmt >>> 8) & 1) === 1, true);
    for (let i = 9; i < 15; i++) setMod(14 - i, 8, ((fmt >>> i) & 1) === 1, true);

    for (let i = 0; i < 8; i++) setMod(8, size - 1 - i, ((fmt >>> i) & 1) === 1, true);
    for (let i = 8; i < 15; i++) setMod(size - 15 + i, 8, ((fmt >>> i) & 1) === 1, true);

    return mat;
  }

  function renderSVG(text, px = 210) {
    const mat = buildMatrix(text);
    const n = mat.length;
    const quiet = 3;
    const view = n + quiet * 2;
    let paths = "";
    for (let r = 0; r < n; r++) {
      for (let c = 0; c < n; c++) {
        if (mat[r][c] === 1) {
          paths += `<rect x="${c + quiet}" y="${r + quiet}" width="1" height="1"/>`;
        }
      }
    }
    return `<svg xmlns="http://www.w3.org/2000/svg" width="${px}" height="${px}" viewBox="0 0 ${view} ${view}" shape-rendering="crispEdges"><rect width="${view}" height="${view}" fill="#ffffff"/><g fill="#0b0f17">${paths}</g></svg>`;
  }

  window.ASTQR = { buildMatrix, renderSVG };
})();
