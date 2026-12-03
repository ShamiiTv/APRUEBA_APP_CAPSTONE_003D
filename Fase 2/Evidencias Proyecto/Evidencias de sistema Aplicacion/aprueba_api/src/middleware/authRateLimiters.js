import rateLimit,{ipKeyGenerator} from 'express-rate-limit';
export function createAuthLimiters(production = process.env.NODE_ENV === 'production') {
const limiterOptions = { windowMs: 15 * 60 * 1000, standardHeaders: true, legacyHeaders: false,
  message: { data: null, error: { code: 'AUTH_RATE_LIMITED', message: 'Demasiados intentos. Intenta más tarde.' }, meta: null } };
// El presupuesto por cuenta se conserva en Firestore; este límite frena el barrido por IP.
const loginLimiter = rateLimit({ ...limiterOptions, max: production ? 60 : 1000,
  skipSuccessfulRequests: true,
  keyGenerator: req => ipKeyGenerator(req.ip),
  handler: (req, res, _next, options) => {
    const retryAfterSeconds = Math.max(1, Math.ceil((req.rateLimit.resetTime.getTime() - Date.now()) / 1000));
    res.set('Retry-After', String(retryAfterSeconds));
    res.set('Cache-Control', 'no-store');
    res.status(options.statusCode).json({
      data: null, error: {code: 'AUTH_RATE_LIMITED', message: 'Demasiados intentos. Intenta más tarde.', details: {retryAfterSeconds}}, meta: null,
    });
  },
});
const registerLimiter = rateLimit({ ...limiterOptions, max: production ? 30 : 1000 });
const recoveryLimiter = rateLimit({ ...limiterOptions, max: production ? 10 : 1000,keyGenerator:req=>req.user?.sub||ipKeyGenerator(req.ip) });
const refreshLimiter=rateLimit({...limiterOptions,max:production?120:1000});
const verificationLimiter = rateLimit({ ...limiterOptions, windowMs:60_000, max:production ? 1 : 1000,
  keyGenerator:req => req.user.sub,
  message:{data:null,error:{code:'VERIFICATION_RATE_LIMITED',message:'Espera un minuto antes de solicitar otro correo.'},meta:null} });
return { loginLimiter, registerLimiter, recoveryLimiter, verificationLimiter, refreshLimiter };
}
