vim9script

const step = 3
const prompt = '[resize mode] "h/j/k/l": resize window, "Enter": OK, "q": Cancel'

def ResizeWidth(delta: number)
  if delta == 0
    return
  endif

  execute 'vertical resize ' .. (delta > 0 ? '+' : '') .. delta
enddef

def ResizeHeight(delta: number)
  if delta == 0
    return
  endif

  execute 'resize ' .. (delta > 0 ? '+' : '') .. delta
enddef

def Cancel()
  redraw
  echo "Cancel!"
enddef

def ShowPrompt()
  redraw
  echo prompt
enddef

def IsQuit(key: string): bool
  return key == 'q'
enddef

def Edges(): dict<bool>
  var cur = winnr()
  return  {
    'left':  winnr('h') == cur,
    'right': winnr('l') == cur,
    'top':   winnr('k') == cur,
    'bottom': winnr('j') == cur,
  }
enddef

def KeyToAct(edges: dict<bool>): dict<func>
  var actions: dict<func> = {}

  if !edges['right']
    actions['h'] = () => ResizeWidth(-step)
    actions['l'] = () => ResizeWidth(step)
  elseif !edges['left']
    actions['h'] = () => ResizeWidth(step)
    actions['l'] = () => ResizeWidth(-step)
  endif

  if !edges['bottom']
    actions['j'] = () => ResizeHeight(step)
    actions['k'] = () => ResizeHeight(-step)
  elseif !edges['top']
    actions['j'] = () => ResizeHeight(-step)
    actions['k'] = () => ResizeHeight(step)
  endif

  return actions
enddef

export def Start()
  var oldMore = &more
  set nomore

  ShowPrompt()
  while true
    var key = getcharstr()
    if IsQuit(key)
      Cancel()
      break
    endif

    var keyToAct = KeyToAct(Edges())
    if has_key(keyToAct, key)
      var Action: func = keyToAct[key]
      Action()
      ShowPrompt()
    endif
  endwhile

  &more = oldMore
enddef
