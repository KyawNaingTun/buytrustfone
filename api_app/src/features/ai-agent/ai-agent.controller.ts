import type { Request, Response } from 'express'
import { aiAgentService } from './ai-agent.service'
import type { AiAgentMessageInput } from './ai-agent.schema'

export class AiAgentController {
  sendMessage = async (req: Request, res: Response) => {
    const { message, image, history } = req.body as AiAgentMessageInput

    const result = await aiAgentService.sendMessage({
      message,
      ...(image !== undefined ? { image } : {}),
      history,
    })

    res.json({ data: result })
  }
}
