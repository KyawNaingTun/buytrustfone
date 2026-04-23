import type { Request, Response } from 'express'
import { searchService } from './search.service'
import { searchDevicesQuerySchema } from './search.schema'

export class SearchController {
  searchDevices = async (req: Request, res: Response) => {
    const params = searchDevicesQuerySchema.parse(req.query)
    const result = await searchService.searchDevices(params)
    res.json({
      data: result.hits,
      meta: { total: result.total, page: result.page, limit: result.limit },
    })
  }
}
