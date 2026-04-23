import { AppError } from './app-error'

export class NotFoundError extends AppError {
  constructor(msg = 'Not found') {
    super(msg, 404, 'NOT_FOUND')
  }
}

export class UnauthorizedError extends AppError {
  constructor(msg = 'Unauthorized') {
    super(msg, 401, 'UNAUTHORIZED')
  }
}

export class ForbiddenError extends AppError {
  constructor(msg = 'Forbidden') {
    super(msg, 403, 'FORBIDDEN')
  }
}

export class ValidationError extends AppError {
  constructor(msg: string) {
    super(msg, 422, 'VALIDATION_ERROR')
  }
}

export class ConflictError extends AppError {
  constructor(msg: string) {
    super(msg, 409, 'CONFLICT')
  }
}
