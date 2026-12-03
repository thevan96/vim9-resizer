vim9script

const defaultStep = 3
const prompt = 'Use [h/j/k/l]: resize window, [=]: equal window, [Enter]: OK, [q/Esc]: quit/cancel'

def ReadStep(): number
  var value = get(g:, 'resizer_step', defaultStep)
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

def Edges(): dict<bool>
  var cur = winnr()
  return  {
    left:  winnr('h') == cur,
    right: winnr('l') == cur,
    top:   winnr('k') == cur,
    bottom: winnr('j') == cur,
  }
enddef

def KeyToAct(edges: dict<bool>, step: number): dict<func>
  var actions: dict<func> = {}
  if !edges.right && !edges.left
    actions.l = () => ShrinkWidth(step)
    actions.h = () => GrowWidth(step)
  elseif !edges.right
    actions.h = () => ShrinkWidth(step)
    actions.l = () => GrowWidth(step)
  elseif !edges.left
    actions.h = () => GrowWidth(step)
    actions.l = () => ShrinkWidth(step)
  endif

  if !edges.bottom && !edges.top
    actions.k = () => GrowHeight(step)
    actions.j = () => ShrinkHeight(step)
  elseif !edges.bottom
    actions.j = () => GrowHeight(step)
    actions.k = () => ShrinkHeight(step)
  elseif !edges.top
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
  var state: dict<any> = { step: ReadStep()}
  var step = <number>state.step

  set nomore
  ShowPrompt()
  while true
    var key = getcharstr()
    if key == 'q' || key == "\<ESC>"
      exe originalLayout
      redraw
      echo 'Cancel!'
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

    var keyToAct = KeyToAct(Edges(), step)
    if has_key(keyToAct, key)
      var Action: func = keyToAct[key]
      Action()
      ShowPrompt()
    endif
  endwhile
enddef
