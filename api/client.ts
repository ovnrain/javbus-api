import got, { type ExtendOptions } from 'got'
import { HttpsProxyAgent } from 'https-proxy-agent'
import type { Agent as HttpsAgent } from 'node:https'
import { SocksProxyAgent } from 'socks-proxy-agent'

import { JAVBUS_TIMEOUT, USER_AGENT } from './constants.js'
import ENV from './env.js'

const PROXY_URL = ENV.HTTP_PROXY ?? ENV.HTTPS_PROXY

export let agent: HttpsProxyAgent<string> | SocksProxyAgent | undefined = undefined

if (PROXY_URL) {
  if (/^https?:\/\//.test(PROXY_URL)) {
    agent = new HttpsProxyAgent(PROXY_URL)
  } else if (PROXY_URL.startsWith('socks')) {
    agent = new SocksProxyAgent(PROXY_URL)
  }
}

const extendOptions: ExtendOptions = {
  headers: {
    'User-Agent': USER_AGENT,
    'accept-language': 'zh-CN,zh;q=0.9,en-US;q=0.8,en;q=0.7',
  },
  timeout: {
    request: JAVBUS_TIMEOUT,
  },
}

if (agent) {
  // 代理类继承的是 http.Agent。Got 把 https 槽位标成 https.Agent。
  extendOptions.agent = { http: agent, https: agent as unknown as HttpsAgent }
}

const client = got.extend(extendOptions)

export default client
