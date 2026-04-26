import type { Request, Response } from 'express'
import { searchService } from './search.service'
import type { SearchDevicesQuery } from './search.schema'

export class SearchController {
  searchDevices = async (req: Request, res: Response) => {
    const params = req.query as unknown as SearchDevicesQuery
    const result = await searchService.searchDevices(params)
    res.json(result)
  }
}
