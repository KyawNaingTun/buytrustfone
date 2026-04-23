import type { Request, Response } from 'express'
import { safeTradingService } from './safe-trading.service'
import { UnauthorizedError, ValidationError } from '../../shared/errors/http-errors'
import type { CreateRequestInput, DisputeRequestInput } from './safe-trading.schema'

function requireUserId(req: Request): string {
  if (!req.user) throw new UnauthorizedError()
  return req.user.id
}

function requireRequestId(req: Request): string {
  const id = req.params.id
  if (!id) throw new ValidationError('Missing safe trading request id')
  return id
}

export class SafeTradingController {
  createRequest = async (req: Request, res: Response) => {
    const buyerId = requireUserId(req)
    const { conversation_id, seller_id } = req.body as CreateRequestInput

    const data = await safeTradingService.createRequest({
      buyerId,
      sellerId: seller_id,
      conversationId: conversation_id,
    })

    res.status(201).json({ data })
  }

  accept = async (req: Request, res: Response) => {
    const adminId = requireUserId(req)
    const data = await safeTradingService.acceptRequest(requireRequestId(req), adminId)
    res.json({ data })
  }

  reject = async (req: Request, res: Response) => {
    const adminId = requireUserId(req)
    const data = await safeTradingService.rejectRequest(requireRequestId(req), adminId)
    res.json({ data })
  }

  verifyPayment = async (req: Request, res: Response) => {
    const adminId = requireUserId(req)
    const data = await safeTradingService.verifyPayment(requireRequestId(req), adminId)
    res.json({ data })
  }

  verifyDelivery = async (req: Request, res: Response) => {
    const adminId = requireUserId(req)
    const data = await safeTradingService.verifyDelivery(requireRequestId(req), adminId)
    res.json({ data })
  }

  complete = async (req: Request, res: Response) => {
    const adminId = requireUserId(req)
    const data = await safeTradingService.complete(requireRequestId(req), adminId)
    res.json({ data })
  }

  dispute = async (req: Request, res: Response) => {
    const userId = requireUserId(req)
    const { reason } = (req.body ?? {}) as DisputeRequestInput
    const data = await safeTradingService.dispute(requireRequestId(req), userId, reason)
    res.json({ data })
  }
}
