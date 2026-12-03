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

def KeyToAct(key: string, step: number): dict<func>
  var actions: dict<func> = {
    h: () => ShrinkWidth(step),
    l: () => GrowWidth(step),
    j: () => GrowHeight(step),
    k: () => ShrinkHeight(step),
  }
  var cur = winnr()
  var left = winnr('h')
  var right = winnr('l')
  var top = winnr('k')
  var bottom = winnr('j')

  var isCurEdgeRight = cur == right
  var isSameHeightLeft = cur != left && winheight(cur) == winheight(left)
  var isSameHeightRight = cur != right && winheight(cur) == winheight(right)
  if isCurEdgeRight || (isSameHeightLeft && !isSameHeightRight)
    actions.h = () => GrowWidth(step)
    actions.l = () => ShrinkWidth(step)
  endif

  var isCurEdgeBottom = cur == bottom
  var isSameWidthTop = cur != top && winwidth(cur) == winwidth(top)
  var isSameWidthBottom = cur != bottom && winwidth(cur) == winwidth(bottom)
  if isCurEdgeBottom || (isSameWidthTop && !isSameWidthBottom)
    actions.j = () => ShrinkHeight(step)
    actions.k = () => GrowHeight(step)
  endif

  return actions
enddef

def RestoreMoreOption(value: bool)
  &more = value
enddef

export def Start()
  var oldMore = &more
  defer RestoreMoreOption(oldMore)

  var originalLayout = winrestcmd()
  var state: dict<any> = { step: ReadStep() }
  var step = <number>state.step

  set nomore

  ShowPrompt()
  while true
    var key = getcharstr()
    if key == 'q' || key == "\<ESC>"
      exe originalLayout
      redraw
      echo 'Quit!'
      break
    elseif key == "\<CR>"
      redraw
      echo 'OK!'
      break
    elseif key == '='
      wincmd =
      ShowPrompt()
      continue
    endif

    var keyToAct = KeyToAct(key, step)
    if has_key(keyToAct, key)
      var Action: func = keyToAct[key]
      Action()
      ShowPrompt()
    endif
  endwhile
enddef
