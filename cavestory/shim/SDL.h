#pragma once
/* Lo poco de SDL que usa misc.cpp para compilar nxextract sin SDL. */
#define SDL_LIL_ENDIAN 1234
#define SDL_BIG_ENDIAN 4321
#define SDL_BYTEORDER SDL_LIL_ENDIAN
