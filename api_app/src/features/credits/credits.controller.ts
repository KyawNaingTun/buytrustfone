import type { Request, Response } from 'express'
import { creditsService } from './credits.service'
import { topupService } from './topup.service'
import { ratesService } from './rates.service'
import { earningsService } from './earnings.service'
import {
  UnauthorizedError,
  ValidationError,
} from '../../shared/errors/http-errors'
import type {
  AttributeReferralInput,
  CreateTopupInput,
  RejectTopupInput,
} from './credits.schema'

function requireUserId(req: Request): string {
  if (!req.user) throw new UnauthorizedError()
  return req.user.id
}

function requireRequestId(req: Request): string {
  const id = req.params.id
  if (typeof id !== 'string' || id.length === 0) {
    throw new ValidationError('Missing top-up request id')
  }
  return id
}

export class CreditsController {
  /** GET /api/credits/wallet — current user's wallet (creates implicit zero balance if missing) */
  wallet = async (req: Request, res: Response) => {
    const userId = requireUserId(req)
    const wallet = await creditsService.getWallet(userId)
    res.json({
      data: wallet ?? {
        id: null,
        user_id: userId,
        balance: 0,
        updated_at: null,
      },
    })
  }

  /** GET /api/credits/balance — just the balance number */
  balance = async (req: Request, res: Response) => {
    const userId = requireUserId(req)
    const balance = await creditsService.getBalance(userId)
    res.json({ data: { balance } })
  }

  /** GET /api/credits/transactions */
  transactions = async (req: Request, res: Response) => {
    const userId = requireUserId(req)
    const limitRaw = req.query.limit
    const limit =
      typeof limitRaw === 'string' && limitRaw.trim() !== ''
        ? Math.min(200, Math.max(1, parseInt(limitRaw, 10) || 50))
        : 50
    const data = await creditsService.getTransactions(userId, limit)
    res.json({ data })
  }

  /** GET /api/credits/packages — public list of active packages */
  packages = async (_req: Request, res: Response) => {
    const data = await topupService.listPackages()
    res.json({ data })
  }

  /** POST /api/credits/topup — create top-up request */
  createTopup = async (req: Request, res: Response) => {
    const userId = requireUserId(req)
    const body = req.body as CreateTopupInput
    const created = await topupService.createRequest({
      userId,
      packageId: body.package_id,
      paymentMethod: body.payment_method,
      ...(body.payment_ref !== undefined ? { paymentRef: body.payment_ref } : {}),
      ...(body.screenshot_url !== undefined
        ? { screenshotUrl: body.screenshot_url }
        : {}),
    })
    res.status(201).json({ data: created })
  }

  /** GET /api/credits/topup — current user's top-up history */
  listMyTopups = async (req: Request, res: Response) => {
    const userId = requireUserId(req)
    const data = await topupService.listMyRequests(userId)
    res.json({ data })
  }

  /** POST /api/credits/topup/:id/approve — admin */
  approveTopup = async (req: Request, res: Response) => {
    const adminId = requireUserId(req)
    const requestId = requireRequestId(req)
    const data = await topupService.approveRequest(requestId, adminId)
    res.json({ data })
  }

  /** POST /api/credits/topup/:id/reject — admin */
  rejectTopup = async (req: Request, res: Response) => {
    const adminId = requireUserId(req)
    const requestId = requireRequestId(req)
    const { note } = req.body as RejectTopupInput
    const data = await topupService.rejectRequest(requestId, adminId, note)
    res.json({ data })
  }

  /** GET /api/credits/rates — public list of current spend rates */
  rates = async (_req: Request, res: Response) => {
    const data = await ratesService.listAll()
    res.json({ data })
  }

  /**
   * POST /api/credits/rates/invalidate-cache — admin trigger so a rate edit
   * propagates immediately rather than after the cache TTL.
   */
  invalidateRatesCache = async (_req: Request, res: Response) => {
    ratesService.invalidate()
    res.json({ data: { ok: true } })
  }

  /** GET /api/credits/earning-rules — public list of free-credit rules */
  earningRules = async (_req: Request, res: Response) => {
    const data = await earningsService.listRules()
    res.json({ data })
  }

  /**
   * GET /api/credits/earnings — current user's already-claimed earnings
   * (rule_key + amount + timestamp). Mobile pairs this with the rules
   * list to render per-rule "earned ✓" status.
   */
  myEarnings = async (req: Request, res: Response) => {
    const userId = requireUserId(req)
    const data = await earningsService.listUserEarnings(userId)
    res.json({ data })
  }

  /**
   * POST /api/credits/referral/attribute — link the current user to a
   * referrer by code. The actual payout is deferred to the DB trigger
   * that fires when the referee verifies their phone.
   */
  attributeReferral = async (req: Request, res: Response) => {
    const userId = requireUserId(req)
    const { referral_code } = req.body as AttributeReferralInput
    const data = await earningsService.attributeReferral(userId, referral_code)
    res.json({ data })
  }

  /** POST /api/credits/award/daily-login — claim today's bonus (idempotent). */
  claimDailyLogin = async (req: Request, res: Response) => {
    const userId = requireUserId(req)
    const data = await earningsService.claimDailyLogin(userId)
    res.json({ data })
  }
}
