vim9script

const defaultStep = 3
const prompt = 'Use h/j/k/l: resize window, =: equal window, Enter: OK, q/Esc: quit'

def ReadStep(): number
  var value = get(g:, 'vim9_resizer_step', defaultStep)
  if type(value) == v:t_number && value > 0
    return <number>value
  endif

  return defaultStep
enddef

def ResizeWidth(delta: number)
  if delta != 0
    execute 'vertical resize ' .. (delta > 0 ? '+' : '') .. delta
  endif
enddef

def GrowWidth(step: number)
  ResizeWidth(step)
enddef

def ShrinkWidth(step: number)
  ResizeWidth(-step)
enddef

def ResizeHeight(delta: number)
  if delta != 0
    execute 'resize ' .. (delta > 0 ? '+' : '') .. delta
  endif
enddef

def GrowHeight(step: number)
  ResizeHeight(step)
enddef

def ShrinkHeight(step: number)
  ResizeHeight(-step)
enddef

def ShowPrompt()
  redraw
  echo prompt
enddef

def QuitOrCancel(prevLayout: string)
  exe prevLayout
  redraw
  echo 'Quit!'
enddef

def EqualsWindow()
  wincmd =
enddef

def Ok()
  redraw
  echo 'OK!'
enddef

def ChangeAct(act: dict<func>, step: number): void
  var cur = winnr()
  var left = winnr('h')
  var right = winnr('l')
  var top = winnr('k')
  var bottom = winnr('j')

  var isEdgeRight = cur == right
  var isSameHeightLeft = cur != left && winheight(cur) == winheight(left)
  var isSameHeightRight = cur != right && winheight(cur) == winheight(right)
  if isEdgeRight || (isSameHeightLeft && !isSameHeightRight)
    act.h = () => GrowWidth(step)
    act.l = () => ShrinkWidth(step)
  endif

  var isEdgeBottom = cur == bottom
  var isSameWidthTop = cur != top && winwidth(cur) == winwidth(top)
  var isSameWidthBottom = cur != bottom && winwidth(cur) == winwidth(bottom)
  if isEdgeBottom || (isSameWidthTop && !isSameWidthBottom)
    act.j = () => ShrinkHeight(step)
    act.k = () => GrowHeight(step)
  endif
enddef

def RestoreMoreOption(value: bool)
  &more = value
enddef

export def Start()
  var oldMore = &more
  set nomore
  defer RestoreMoreOption(oldMore)

  var originalLayout = winrestcmd()
  var step = ReadStep()

  var keyWithActions: dict<func> = {
    h: () => ShrinkWidth(step),
    l: () => GrowWidth(step),
    j: () => GrowHeight(step),
    k: () => ShrinkHeight(step),
    q: () => QuitOrCancel(originalLayout),
    "\<Esc>": () => QuitOrCancel(originalLayout),
    "\<CR>": Ok,
    '=': EqualsWindow,
  }
  ChangeAct(keyWithActions, step)

  while true
    ShowPrompt()
    var key = getcharstr()
    if has_key(keyWithActions, key)
      keyWithActions[key]()
    endif

    if key == 'q' || key == "\<Esc>" || key == "\<CR>"
      break
    endif
  endwhile

enddef
