import { Config, PaletteColor } from '../types'
type Grid = {color: PaletteColor|null}[][]
interface StatItem { color: PaletteColor; count: number }
export function exportOfflineHtml(grid: Grid, cfg: Config, stats: StatItem[]){
  const cellSize = 16
  let cellsHtml = ''
  for(let y=0; y<cfg.gridH; y++){
    for(let x=0; x<cfg.gridW; x++){
      const p = grid[y][x]
      const bg = p.color ? p.color.hex : '#fff'
      const label = p.color ? p.color.code : ''
      cellsHtml += `<div style="width:${cellSize}px;height:${cellSize}px;background:${bg};border:1px #aaa solid;display:flex;align-items:center;justify-content:center;font-size:8px">${label}</div>`
    }
  }
  const total = stats.reduce((s,i)=>s+i.count,0)
  let listHtml = ''
  for(const item of stats){
    const c = item.color
    listHtml += `<div><span style="display:inline-block;width:12px;height:12px;background:${c.hex};margin-right:4px"></span>${c.code} ${c.name} ×${item.count}</div>`
  }
  const html = `<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<title>拼豆图纸 ${cfg.brand} ${cfg.gridW}×${cfg.gridH}</title>
<style>
.wrap{display:grid;grid-template-columns:repeat(${cfg.gridW}, ${cellSize}px);gap:0}
</style>
</head>
<body>
<h2>${cfg.brand} ${cfg.gridW}×${cfg.gridH}｜总豆量 ${total}</h2>
<div class="wrap">${cellsHtml}</div>
<h3>用料清单</h3>
${listHtml}
</body>
</html>`
  const blob = new Blob([html], {type:'text/html;charset=utf-8'})
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = '拼豆离线图纸.html'
  a.click()
  URL.revokeObjectURL(url)
}
