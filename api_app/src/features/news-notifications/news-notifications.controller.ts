import type { Request, Response } from 'express'
import { newsNotificationsService } from './news-notifications.service'
import {
  UnauthorizedError,
  ValidationError,
} from '../../shared/errors/http-errors'
import type {
  CreateNewsNotificationDto,
  UpdateNewsNotificationDto,
} from './news-notifications.schema'

function requireUserId(req: Request): string {
  if (!req.user) throw new UnauthorizedError()
  return req.user.id
}

function requireId(req: Request): string {
  const raw = req.params.id
  const id = Array.isArray(raw) ? raw[0] : raw
  if (!id) throw new ValidationError('Missing news notification id')
  return id
}

export class NewsNotificationsController {
  list = async (_req: Request, res: Response) => {
    const data = await newsNotificationsService.list()
    res.json({ data })
  }

  get = async (req: Request, res: Response) => {
    const data = await newsNotificationsService.getById(requireId(req))
    res.json({ data })
  }

  create = async (req: Request, res: Response) => {
    const adminId = requireUserId(req)
    const dto = req.body as CreateNewsNotificationDto
    const data = await newsNotificationsService.create(dto, adminId)
    res.status(201).json({ data })
  }

  update = async (req: Request, res: Response) => {
    const dto = req.body as UpdateNewsNotificationDto
    const data = await newsNotificationsService.update(requireId(req), dto)
    res.json({ data })
  }

  remove = async (req: Request, res: Response) => {
    const data = await newsNotificationsService.remove(requireId(req))
    res.json({ data })
  }

  send = async (req: Request, res: Response) => {
    const data = await newsNotificationsService.send(requireId(req))
    res.json({ data })
  }
}
