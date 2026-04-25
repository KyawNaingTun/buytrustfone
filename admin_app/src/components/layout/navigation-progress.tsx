'use client'

import { useEffect, useRef, useState } from 'react'
import { usePathname } from 'next/navigation'

const SHOW_DELAY_MS = 80
const TRICKLE_INTERVAL_MS = 300
const COMPLETE_HOLD_MS = 200

export function NavigationProgress() {
  const pathname = usePathname()
  const [width, setWidth] = useState(0)
  const [visible, setVisible] = useState(false)
  const navigatingRef = useRef(false)
  const showTimeoutRef = useRef<number | null>(null)
  const trickleIntervalRef = useRef<number | null>(null)
  const doneTimeoutRef = useRef<number | null>(null)

  const clearTimers = () => {
    if (showTimeoutRef.current) {
      clearTimeout(showTimeoutRef.current)
      showTimeoutRef.current = null
    }
    if (trickleIntervalRef.current) {
      clearInterval(trickleIntervalRef.current)
      trickleIntervalRef.current = null
    }
    if (doneTimeoutRef.current) {
      clearTimeout(doneTimeoutRef.current)
      doneTimeoutRef.current = null
    }
  }

  const start = () => {
    clearTimers()
    navigatingRef.current = true
    showTimeoutRef.current = window.setTimeout(() => {
      setVisible(true)
      setWidth(8)
      trickleIntervalRef.current = window.setInterval(() => {
        setWidth((prev) => {
          if (prev >= 90) return prev
          const step = prev < 30 ? 6 : prev < 60 ? 3 : 1
          return Math.min(prev + step, 90)
        })
      }, TRICKLE_INTERVAL_MS)
    }, SHOW_DELAY_MS)
  }

  const finish = () => {
    clearTimers()
    if (!visible) {
      navigatingRef.current = false
      return
    }
    setWidth(100)
    doneTimeoutRef.current = window.setTimeout(() => {
      setVisible(false)
      setWidth(0)
      navigatingRef.current = false
    }, COMPLETE_HOLD_MS)
  }

  useEffect(() => {
    const onClick = (event: MouseEvent) => {
      if (event.defaultPrevented) return
      if (event.button !== 0) return
      if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) {
        return
      }

      const anchor = (event.target as HTMLElement | null)?.closest('a')
      if (!anchor) return
      if (anchor.target && anchor.target !== '_self') return
      if (anchor.hasAttribute('download')) return

      const href = anchor.getAttribute('href')
      if (
        !href ||
        href.startsWith('#') ||
        href.startsWith('mailto:') ||
        href.startsWith('tel:')
      ) {
        return
      }

      let url: URL
      try {
        url = new URL(anchor.href, window.location.href)
      } catch {
        return
      }
      if (url.origin !== window.location.origin) return
      if (
        url.pathname === window.location.pathname &&
        url.search === window.location.search
      ) {
        return
      }

      start()
    }

    document.addEventListener('click', onClick)
    return () => {
      document.removeEventListener('click', onClick)
      clearTimers()
    }
  }, [])

  useEffect(() => {
    if (navigatingRef.current) finish()
  }, [pathname])

  return (
    <div
      aria-hidden
      className="pointer-events-none fixed inset-x-0 top-0 z-[60] h-[2px]"
    >
      <div
        className="h-full bg-primary shadow-[0_0_8px_currentColor] text-primary"
        style={{
          width: `${width}%`,
          opacity: visible ? 1 : 0,
          transition:
            'width 300ms ease-out, opacity 200ms ease-out',
        }}
      />
    </div>
  )
}
