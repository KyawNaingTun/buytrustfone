'use client'

import { useTransition } from 'react'
import { BadgeCheck, ShieldOff } from 'lucide-react'
import { toast } from 'sonner'
import { Button } from '@/components/ui/button'
import { setUserVerified } from '../actions'

export function VerifyUserButton({
  userId,
  isVerified,
}: {
  userId: string
  isVerified: boolean
}) {
  const [isPending, startTransition] = useTransition()

  const onClick = () => {
    const next = !isVerified
    startTransition(async () => {
      try {
        await setUserVerified(userId, next)
        toast.success(next ? 'User marked as verified.' : 'Verification removed.')
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Failed to update.')
      }
    })
  }

  return (
    <Button
      type="button"
      variant={isVerified ? 'outline' : 'default'}
      size="sm"
      disabled={isPending}
      onClick={onClick}
      className="gap-1.5"
    >
      {isVerified ? (
        <ShieldOff className="size-4" />
      ) : (
        <BadgeCheck className="size-4" />
      )}
      {isPending ? 'Saving…' : isVerified ? 'Remove verification' : 'Verify user'}
    </Button>
  )
}
