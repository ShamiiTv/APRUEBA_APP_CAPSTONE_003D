import test from 'node:test';
import assert from 'node:assert/strict';
import express from 'express';
import { createAuthLimiters } from '../src/middleware/authRateLimiters.js';

test('Verification resend is limited by Firebase UID rather than shared source IP',async()=>{
  const app=express();
  const {verificationLimiter}=createAuthLimiters(true);
  app.post('/verify',(req,res,next)=>{req.user={sub:req.headers['x-test-user']};next();},verificationLimiter,(req,res)=>res.json({sent:true}));
  const server=app.listen(0,'127.0.0.1');await new Promise(resolve=>server.once('listening',resolve));
  const request=uid=>fetch(`http://127.0.0.1:${server.address().port}/verify`,{method:'POST',headers:{'x-test-user':uid}});
  try{
    assert.equal((await request('one')).status,200);
    const denied=await request('one');assert.equal(denied.status,429);assert.equal((await denied.json()).error.code,'VERIFICATION_RATE_LIMITED');
    assert.equal((await request('two')).status,200);
  }finally{await new Promise(resolve=>server.close(resolve));}
});
test('Successful logins do not consume the IP budget; failed requests across accounts share it', async () => {
  const app=express();app.use(express.json());
  const {loginLimiter,registerLimiter}=createAuthLimiters(true);
  app.post('/login',loginLimiter,(req,res)=>res.status(req.body.fail?401:200).json({ok:!req.body.fail}));
  app.post('/register',registerLimiter,(req,res)=>res.json({ok:true}));
  const server=app.listen(0,'127.0.0.1');await new Promise(resolve=>server.once('listening',resolve));
  const base=`http://127.0.0.1:${server.address().port}`;
  const post=async(path,email,fail=false)=>{const r=await fetch(base+path,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email,fail})});await r.text();return r.status;};
  try{
    for(let i=0;i<12;i++)assert.equal(await post('/login','test@example.com'),200);
    for(let i=0;i<60;i++)assert.equal(await post('/login','test@example.com',true),401);
    assert.equal(await post('/login','TEST@example.com',true),429);
    assert.equal(await post('/login','other@example.com'),429);
    assert.equal(await post('/register','new@example.com'),200);
  }finally{await new Promise(resolve=>server.close(resolve));}
});
