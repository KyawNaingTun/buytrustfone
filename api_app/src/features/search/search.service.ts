import { elasticsearch } from '../../config/elasticsearch'
import type { SearchDevicesQuery } from './search.schema'

export class SearchService {
  async searchDevices(params: SearchDevicesQuery) {
    const { q, brand, minPrice, maxPrice, ram, storage, processor, sort, page, limit } =
      params
    const from = (page - 1) * limit

    const must: object[] = [{ term: { status: 'active' } }]
    const filter: object[] = []

    if (q) {
      must.push({
        multi_match: {
          query: q,
          fields: ['title^3', 'description', 'brand', 'model'],
          fuzziness: 'AUTO',
        },
      })
    }
    if (brand) filter.push({ term: { 'brand.keyword': brand } })
    if (minPrice !== undefined || maxPrice !== undefined) {
      filter.push({
        range: {
          price: {
            ...(minPrice !== undefined ? { gte: minPrice } : {}),
            ...(maxPrice !== undefined ? { lte: maxPrice } : {}),
          },
        },
      })
    }
    if (ram) filter.push({ term: { 'specifications.ram.keyword': ram } })
    if (storage) filter.push({ term: { 'specifications.storage.keyword': storage } })
    if (processor) filter.push({ match: { 'specifications.processor': processor } })

    const sortClause: unknown[] =
      sort === 'price_asc'
        ? [{ price: 'asc' }]
        : sort === 'price_desc'
          ? [{ price: 'desc' }]
          : sort === 'newest'
            ? [{ created_at: 'desc' }]
            : ['_score']

    const result = await elasticsearch.search({
      index: 'devices',
      from,
      size: limit,
      query: { bool: { must, filter } },
      sort: sortClause as never,
    })

    const totalRaw = result.hits.total
    const total =
      typeof totalRaw === 'number' ? totalRaw : (totalRaw?.value ?? 0)

    return {
      hits: result.hits.hits.map((h) => h._source),
      total,
      page,
      limit,
    }
  }
}

export const searchService = new SearchService()
