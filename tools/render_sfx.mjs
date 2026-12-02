import fs from 'fs';
import { OfflineAudioContext } from 'node-web-audio-api';
const src = fs.readFileSync('audio_src.js','utf8');
const SR = 44100;
function wav(buf, path){
  const ch = buf.numberOfChannels, n = buf.length;
  const data = new Int16Array(n*ch);
  const C=[...Array(ch).keys()].map(i=>buf.getChannelData(i));
  let peak=0; for(const c of C) for(let i=0;i<n;i++) peak=Math.max(peak,Math.abs(c[i]));
  // recorta silencio final
  let end=n; while(end>1000 && C.every(c=>Math.abs(c[end-1])<0.0015)) end--;
  const g = peak>0.98? 0.98/peak : 1;
  for(let i=0;i<end;i++) for(let k=0;k<ch;k++) data[i*ch+k]=Math.max(-1,Math.min(1,C[k][i]*g))*32767;
  const b=Buffer.alloc(44+end*ch*2);
  b.write('RIFF',0);b.writeUInt32LE(36+end*ch*2,4);b.write('WAVE',8);b.write('fmt ',12);b.writeUInt32LE(16,16);b.writeUInt16LE(1,20);b.writeUInt16LE(ch,22);b.writeUInt32LE(SR,24);b.writeUInt32LE(SR*ch*2,28);b.writeUInt16LE(ch*2,32);b.writeUInt16LE(16,34);b.write('data',36);b.writeUInt32LE(end*ch*2,40);
  Buffer.from(data.buffer).copy(b,44,0,end*ch*2);
  fs.writeFileSync(path,b);
}
const jobs = [];
const W=['espada','lanza','martillo','dagas','arco'];
for (const w of W){ for(const h of [0,1]) jobs.push([`swing_${w}${h?'_h':''}`, `sfx.swing(${h},'${w}')`]); jobs.push([`hit_${w}`, `sfx.hit(0,'${w}')`]); jobs.push([`hit_${w}_h`, `sfx.hit(1,'${w}')`]); }
for (const k of ['block','zap','thunder','fire','boom','rock','quake','wind','light','chime','dark','magic','dash','jump','hurt','die','wave','pick','shoot','bow']) jobs.push([k, `sfx.${k}()`]);
fs.mkdirSync('out',{recursive:true});
for (const [name, call] of jobs){
  for (let v=0; v<3; v++){
    const ctx = new OfflineAudioContext(2, SR*3.5, SR);
    const fn = new Function('ctx','CFG','pl','clock', `
      const window = { AudioContext: function(){ return ctx } };
      ${src}
      try { if (typeof sfx.block === 'function') {} } catch(e){}
      initAudio();
      ${call};
    `);
    try { fn(ctx, {vol:1}, {weapon:'espada'}, 1000+v); } catch(e){ console.log('ERR', name, e.message); continue; }
    const buf = await ctx.startRendering();
    wav(buf, `out/${name}_${v}.wav`);
  }
}
console.log('listo', fs.readdirSync('out').length);
