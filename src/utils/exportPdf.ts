import { PDFDocument, rgb } from 'pdf-lib'
import { Config, PaletteColor } from '../types'
type Grid = {color: PaletteColor|null}[][]
interface StatItem { color: PaletteColor; count: number }
export async function exportPdf(grid: Grid, cfg: Config, stats: StatItem[]) {
  const pdfDoc = await PDFDocument.create()
  const page = pdfDoc.addPage([595, 842])
  const { width, height } = page.getSize()
  const margin = 40
  const cellSize = Math.min((width - margin*2)/cfg.gridW, (height - margin*2 - 120)/cfg.gridH)
  for(let y=0; y<cfg.gridH; y++){
    for(let x=0; x<cfg.gridW; x++){
      const cell = grid[y][x]
      const color = cell.color
      const px = margin + x * cellSize
      const py = height - margin - (y+1)*cellSize
      if(color){
        const r = parseInt(color.hex.slice(1,3),16)/255
        const g = parseInt(color.hex.slice(3,5),16)/255
        const b = parseInt(color.hex.slice(5,7),16)/255
        page.drawRectangle({x:px,y:py,width:cellSize,height:cellSize, color: rgb(r,g,b)})
      }
      page.drawRectangle({x:px,y:py,width:cellSize,height:cellSize, borderColor: rgb(0,0,0), borderWidth:0.4})
    }
  }
  page.drawText(`${cfg.brand} ${cfg.gridW}×${cfg.gridH}`, {x:margin, y: height - 20, size:12})
  const pdfBytes = await pdfDoc.save()
  return pdfBytes
}
