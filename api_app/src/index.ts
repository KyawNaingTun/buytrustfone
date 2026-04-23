import { createApp } from './app'
import { env } from './config/env'
import { logger } from './shared/utils/logger'

const app = createApp()

app.listen(Number(env.PORT), () => {
  logger.info(`API backend running on port ${env.PORT} [${env.NODE_ENV}]`)
})
