// 仅在一次双远程同步期间，将工作台的回环端口转接到本机已配置的 SOCKS5 服务。
import { writeFileSync } from 'node:fs';
import { connect, createServer } from 'node:net';

const host = '127.0.0.1';
const port = Number(process.argv[2]);
const readyFile = process.argv[3];
if (!Number.isInteger(port) || port < 1 || port > 65535 || port === 7890 || !readyFile) {
  throw new Error('本地 SOCKS5 代理端口或启动参数无效');
}

const parent = process.ppid;
setInterval(() => {
  if (process.ppid !== parent) process.exit(1);
}, 2000).unref();

// 先确认端口确实提供 SOCKS5，再允许工作台使用它。
const probe = connect({ host, port }, () => probe.write(Buffer.from([5, 1, 0])));
probe.setTimeout(3000, () => probe.destroy(new Error('代理握手超时')));
const response = [];
probe.on('data', chunk => {
  response.push(...chunk.subarray(0, 2));
  if (response.length < 2) return;
  probe.destroy();
  if (response[0] !== 5 || response[1] !== 0) throw new Error('本地代理不支持免认证 SOCKS5');

  const server = createServer({ allowHalfOpen: true }, client => {
    const upstream = connect({ host, port, allowHalfOpen: true });
    const close = () => {
      upstream.destroy();
      client.destroy();
    };
    upstream.on('error', close);
    client.on('error', close);
    client.pipe(upstream).pipe(client);
  });
  server.listen(7890, host, () => writeFileSync(readyFile, 'ready', { flag: 'wx' }));
});
