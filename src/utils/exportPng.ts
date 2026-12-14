export function exportPng(canvas: HTMLCanvasElement | null){
  if(!canvas) return
  const a = document.createElement('a')
  a.href = canvas.toDataURL('image/png')
  a.download = '拼豆图纸.png'
  a.click()
}
