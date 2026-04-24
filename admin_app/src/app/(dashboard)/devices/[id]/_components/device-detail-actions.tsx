'use client'

import { useState, useTransition } from 'react'
import { Check, Trash2, X } from 'lucide-react'
import { toast } from 'sonner'
import { Button } from '@/components/ui/button'
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from '@/components/ui/alert-dialog'
import type { DeviceStatus } from '@/types/device.types'
import { approveDevice, deleteDevice, rejectDevice } from '../actions'

export function DeviceDetailActions({
  deviceId,
  status,
}: {
  deviceId: string
  status: DeviceStatus
}) {
  const [isPending, startTransition] = useTransition()
  const [confirmDelete, setConfirmDelete] = useState(false)

  const run = (fn: () => Promise<void>, successMsg: string) => {
    startTransition(async () => {
      try {
        await fn()
        toast.success(successMsg)
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Action failed.')
      }
    })
  }

  return (
    <>
      <div className="flex flex-wrap gap-2">
        {status !== 'active' ? (
          <Button
            onClick={() =>
              run(() => approveDevice(deviceId), 'Device approved.')
            }
            disabled={isPending}
            className="gap-1.5"
          >
            <Check className="size-4" />
            Approve
          </Button>
        ) : null}

        {status !== 'rejected' ? (
          <Button
            variant="outline"
            onClick={() =>
              run(() => rejectDevice(deviceId), 'Device rejected.')
            }
            disabled={isPending}
            className="gap-1.5"
          >
            <X className="size-4" />
            Reject
          </Button>
        ) : null}

        <Button
          variant="destructive"
          onClick={() => setConfirmDelete(true)}
          disabled={isPending}
          className="gap-1.5"
        >
          <Trash2 className="size-4" />
          Delete
        </Button>
      </div>

      <AlertDialog open={confirmDelete} onOpenChange={setConfirmDelete}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Delete this device?</AlertDialogTitle>
            <AlertDialogDescription>
              This permanently removes the device and all its images. This
              cannot be undone.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              className="bg-destructive text-white hover:bg-destructive/90"
              disabled={isPending}
              onClick={(e) => {
                e.preventDefault()
                setConfirmDelete(false)
                run(
                  () => deleteDevice(deviceId, { redirectToList: true }),
                  'Device deleted.',
                )
              }}
            >
              Delete
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  )
}
