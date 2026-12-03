vim9script

const defaultStep = 3
const prompt = 'Use h/l: shrink/grow width j/k: shrink/grow height, =: equal window, Enter: OK, q/Esc: quit'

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

def KeyToAct(key: string, step: number): dict<func>
  var actions: dict<func> = {}
  actions.h = () => ShrinkWidth(step)
  actions.l = () => GrowWidth(step)
  actions.k = () => GrowHeight(step)
  actions.j = () => ShrinkHeight(step)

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
