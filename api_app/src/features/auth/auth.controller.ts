import type { Request, Response } from 'express'
import { authService } from './auth.service'
import type { LoginInput } from './auth.schema'

export class AuthController {
  login = async (req: Request, res: Response) => {
    const { email, password } = req.body as LoginInput
    const result = await authService.login({ email, password })
    res.json({ data: result })
  }
}
