#!/usr/bin/env node
// send-voice.mjs - 通过 QQ Bot API 发送语音消息
// 用法: node send-voice.mjs <silk文件路径> <openid> <appId> <clientSecret>

import fs from 'fs';
import path from 'path';

const [,, silkFile, openid, appId, clientSecret] = process.argv;

if (!silkFile || !openid || !appId || !clientSecret) {
  console.error('用法: node send-voice.mjs <silk文件路径> <openid> <appId> <clientSecret>');
  process.exit(1);
}

const API_BASE = 'https://api.sgroup.qq.com';
const TOKEN_URL = 'https://bots.qq.com/app/getAppAccessToken';

// 获取 AccessToken
async function getAccessToken() {
  const resp = await fetch(TOKEN_URL, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ appId, clientSecret }),
  });
  const data = await resp.json();
  return data.access_token;
}

// 上传语音文件并发送
async function sendVoice(accessToken) {
  const silkData = fs.readFileSync(silkFile);
  const base64Data = silkData.toString('base64');

  // 上传富媒体文件 (VOICE = 3)
  const uploadResp = await fetch(`${API_BASE}/v2/users/${openid}/files`, {
    method: 'POST',
    headers: {
      'Authorization': `QQBot ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      file_type: 3,  // VOICE
      file_data: base64Data,
      srv_send_msg: false,
    }),
  });
  const uploadData = await uploadResp.json();
  console.log('上传结果:', JSON.stringify(uploadData));

  if (!uploadData.file_info) {
    throw new Error('上传失败: ' + JSON.stringify(uploadData));
  }

  // 发送语音消息
  const sendResp = await fetch(`${API_BASE}/v2/users/${openid}/messages`, {
    method: 'POST',
    headers: {
      'Authorization': `QQBot ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      msg_type: 7,  // 富媒体消息
      media: { file_info: uploadData.file_info },
      msg_seq: 1,
    }),
  });
  const sendData = await sendResp.json();
  console.log('发送结果:', JSON.stringify(sendData));
  return sendData;
}

try {
  const accessToken = await getAccessToken();
  await sendVoice(accessToken);
} catch (err) {
  console.error('错误:', err.message);
  process.exit(1);
}
