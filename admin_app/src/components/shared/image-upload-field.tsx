'use client'

import Image from 'next/image'
import { useRef, useState } from 'react'
import { Loader2, Trash2, Upload } from 'lucide-react'
import { toast } from 'sonner'
import { Button } from '@/components/ui/button'
import { createSupabaseBrowserClient } from '@/lib/supabase/client'
import { cn } from '@/lib/utils'

const MAX_BYTES = 5 * 1024 * 1024
const ACCEPT = 'image/jpeg,image/png,image/webp,image/svg+xml'

type ImageUploadFieldProps = {
  /** Current public URL of the uploaded image, or null/empty if none. */
  value: string | null
  /** Called whenever the URL changes (after successful upload or removal). */
  onChange: (url: string | null) => void
  /**
   * Storage bucket id to upload into — e.g. `'brands'` or `'collections'`.
   * Files land at `<bucket>/<slug-or-random>-<ts>.<ext>`.
   */
  bucket: string
  /**
   * Optional file-name hint (typically the form's slug) so uploads are
   * traceable. Falsey → a short random string is used.
   */
  fileNameHint?: string
  disabled?: boolean
  /** Pixel size of the preview square. Default 96. */
  previewSize?: number
}

export function ImageUploadField({
  value,
  onChange,
  bucket,
  fileNameHint,
  disabled = false,
  previewSize = 96,
}: ImageUploadFieldProps) {
  const inputRef = useRef<HTMLInputElement>(null)
  const [uploading, setUploading] = useState(false)

  const pickFile = () => {
    if (disabled || uploading) return
    inputRef.current?.click()
  }

  const handleFile = async (file: File) => {
    if (file.size > MAX_BYTES) {
      toast.error('Image must be 5 MB or smaller.')
      return
    }
    setUploading(true)
    try {
      const supabase = createSupabaseBrowserClient()
      const ext = extFor(file)
      const baseName = slugify(fileNameHint) || randomId()
      const path = `${baseName}-${Date.now()}.${ext}`

      const { error } = await supabase.storage
        .from(bucket)
        .upload(path, file, {
          cacheControl: '3600',
          contentType: file.type || undefined,
          upsert: false,
        })
      if (error) throw error

      const { data } = supabase.storage.from(bucket).getPublicUrl(path)
      onChange(data.publicUrl)
      toast.success('Image uploaded.')
    } catch (err) {
      toast.error(err instanceof Error ? err.message : 'Upload failed.')
    } finally {
      setUploading(false)
      if (inputRef.current) inputRef.current.value = ''
    }
  }

  const remove = () => {
    if (disabled || uploading) return
    onChange(null)
  }

  const previewSrc = value && value.length > 0 ? value : null

  return (
    <div className="flex items-start gap-4">
      <div
        className={cn(
          'relative shrink-0 overflow-hidden rounded-md border bg-muted',
          previewSrc ? '' : 'flex items-center justify-center text-xs text-muted-foreground',
        )}
        style={{ width: previewSize, height: previewSize }}
      >
        {previewSrc ? (
          <Image
            src={previewSrc}
            alt="Preview"
            fill
            sizes={`${previewSize}px`}
            className="object-cover"
            unoptimized
          />
        ) : (
          <span>No image</span>
        )}
        {uploading ? (
          <div className="absolute inset-0 grid place-items-center bg-black/40">
            <Loader2 className="size-5 animate-spin text-white" />
          </div>
        ) : null}
      </div>

      <div className="flex flex-1 flex-col gap-2">
        <div className="flex flex-wrap gap-2">
          <Button
            type="button"
            variant="outline"
            size="sm"
            onClick={pickFile}
            disabled={disabled || uploading}
            className="gap-1.5"
          >
            <Upload className="size-4" />
            {previewSrc ? 'Replace' : 'Upload image'}
          </Button>
          {previewSrc ? (
            <Button
              type="button"
              variant="ghost"
              size="sm"
              onClick={remove}
              disabled={disabled || uploading}
              className="gap-1.5 text-destructive hover:text-destructive"
            >
              <Trash2 className="size-4" />
              Remove
            </Button>
          ) : null}
        </div>
        <p className="text-xs text-muted-foreground">
          PNG, JPG, WebP, or SVG. Up to 5 MB.
        </p>
      </div>

      <input
        ref={inputRef}
        type="file"
        accept={ACCEPT}
        className="hidden"
        onChange={(e) => {
          const file = e.target.files?.[0]
          if (file) handleFile(file)
        }}
      />
    </div>
  )
}

function extFor(file: File): string {
  const fromName = file.name.split('.').pop()?.toLowerCase()
  if (fromName && /^[a-z0-9]{1,5}$/.test(fromName)) return fromName
  switch (file.type) {
    case 'image/jpeg':
      return 'jpg'
    case 'image/png':
      return 'png'
    case 'image/webp':
      return 'webp'
    case 'image/svg+xml':
      return 'svg'
    default:
      return 'bin'
  }
}

function slugify(input: string | undefined): string {
  if (!input) return ''
  return input
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
    .slice(0, 60)
}

function randomId(): string {
  return Math.random().toString(36).slice(2, 10)
}
