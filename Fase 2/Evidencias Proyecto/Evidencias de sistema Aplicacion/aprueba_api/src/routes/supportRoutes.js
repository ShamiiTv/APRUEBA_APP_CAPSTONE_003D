import { Router } from 'express';
import { createSupportTicket, getMyTickets, getMyCorrections, submitCorrection } from '../controllers/supportController.js';
import { authenticateToken } from '../middleware/auth.js';

const router = Router();
router.use(authenticateToken);

router.get('/tickets', getMyTickets);
router.post('/tickets', createSupportTicket);
router.get('/corrections', getMyCorrections);
router.post('/corrections', submitCorrection);

export default router;