FIRST_LEVEL_KEY = "SUPER"
SECOND_LEVEL_KEY = "SUPER + SHIFT"

function first_level_key(key)
  return FIRST_LEVEL_KEY .. " + " .. key
end

function second_level_key(key)
  return SECOND_LEVEL_KEY .. " + " .. key
end
