/*
** Test runner for lua51.dll.
**
** Usage:
**   runner.exe <dll> <script.lua> [interp|hot|default]
**   runner.exe <dll> --exports <symbols.txt>
**   runner.exe <dll> --abi
**   runner.exe <dll> --bytecode
**
** The runner loads the DLL at run time. Thus one runner binary can test
** the original Noita DLL and the patched DLL with the same code.
** All script output goes through the CRT of the DLL (Lua "print").
*/

#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct lua_State lua_State;
typedef int (*lua_CFunction)(lua_State *L);

#define LUA_GLOBALSINDEX	(-10002)

static lua_State *(*p_luaL_newstate)(void);
static void (*p_luaL_openlibs)(lua_State *L);
static int (*p_luaL_loadbuffer)(lua_State *L, const char *b, size_t sz,
				const char *name);
static int (*p_lua_pcall)(lua_State *L, int na, int nr, int ef);
static void (*p_lua_getfield)(lua_State *L, int idx, const char *k);
static void (*p_lua_setfield)(lua_State *L, int idx, const char *k);
static void (*p_lua_insert)(lua_State *L, int idx);
static void (*p_lua_settop)(lua_State *L, int idx);
static void (*p_lua_createtable)(lua_State *L, int na, int nh);
static void (*p_lua_pushcclosure)(lua_State *L, lua_CFunction f, int n);
static void (*p_lua_pushstring)(lua_State *L, const char *s);
static void (*p_lua_close)(lua_State *L);

static HMODULE dll;

static void *need(const char *name)
{
  void *p = (void *)GetProcAddress(dll, name);
  if (!p) {
    fprintf(stderr, "runner: missing export %s\n", name);
    exit(3);
  }
  return p;
}

static char *readfile(const char *fn, size_t *len)
{
  FILE *fp = fopen(fn, "rb");
  char *buf;
  long n;
  if (!fp) { fprintf(stderr, "runner: cannot open %s\n", fn); exit(2); }
  fseek(fp, 0, SEEK_END);
  n = ftell(fp);
  fseek(fp, 0, SEEK_SET);
  buf = (char *)malloc((size_t)n + 1);
  if (fread(buf, 1, (size_t)n, fp) != (size_t)n) exit(2);
  buf[n] = 0;
  fclose(fp);
  *len = (size_t)n;
  return buf;
}

/* Run a chunk. Report errors with the Lua "print" of the DLL. */
static int run(lua_State *L, const char *code, size_t len, const char *name)
{
  int st = p_luaL_loadbuffer(L, code, len, name);
  if (st == 0) st = p_lua_pcall(L, 0, 0, 0);
  if (st != 0) {
    p_lua_getfield(L, LUA_GLOBALSINDEX, "print");
    p_lua_pushstring(L, "RUNNER-ERROR:");
    p_lua_insert(L, -3);
    p_lua_insert(L, -3);
    p_lua_pcall(L, 2, 0, 0);
  }
  p_lua_settop(L, 0);
  return st;
}

/* Put the Noita-imported lj_cf_* functions into the global "_noita".
** Thus tests can call the internal entry points like the game does.
*/
static void reg_noita(lua_State *L, const char *listfn)
{
  size_t len;
  char *buf = readfile(listfn, &len), *line, *ctx = NULL;
  p_lua_createtable(L, 0, 64);
  for (line = strtok_s(buf, "\r\n", &ctx); line;
       line = strtok_s(NULL, "\r\n", &ctx)) {
    if (strncmp(line, "lj_cf_", 6) == 0) {
      lua_CFunction f = (lua_CFunction)GetProcAddress(dll, line);
      if (f) {
	p_lua_pushcclosure(L, f, 0);
	p_lua_setfield(L, -2, line + 6);
      }
    }
  }
  p_lua_setfield(L, LUA_GLOBALSINDEX, "_noita");
  free(buf);
}

static int check_exports(const char *listfn)
{
  size_t len;
  char *buf = readfile(listfn, &len), *line, *ctx = NULL;
  int missing = 0, total = 0;
  for (line = strtok_s(buf, "\r\n", &ctx); line;
       line = strtok_s(NULL, "\r\n", &ctx)) {
    if (!*line || *line == '#') continue;
    total++;
    if (!GetProcAddress(dll, line)) {
      printf("MISSING %s\n", line);
      missing++;
    }
  }
  printf("exports: %d checked, %d missing\n", total, missing);
  return missing ? 1 : 0;
}

/* Call exported io_* functions with the 2.0.4 signatures, as Noita can.
** The runner and the DLL share MSVCR120. Thus a FILE * is valid in both.
*/
#define GCROOT_IO_OUTPUT_ID	37	/* GCROOT_IO_OUTPUT for x86, no 5.2. */

static void print_top(lua_State *L, int n)
{
  p_lua_getfield(L, LUA_GLOBALSINDEX, "print");
  p_lua_insert(L, -(n+1));
  p_lua_pcall(L, n, 0, 0);
}

static int abi_test(void)
{
  int (*p_io_file_write)(lua_State *, FILE *, int) = need("io_file_write");
  int (*p_io_file_read)(lua_State *, FILE *, int) = need("io_file_read");
  FILE *(*p_io_stdfile)(lua_State *, ptrdiff_t) = need("io_stdfile");
  lua_State *L = p_luaL_newstate();
  FILE *fp = fopen("abi_test.tmp", "w+b");
  int n;
  if (!fp) { printf("cannot open abi_test.tmp\n"); return 2; }
  p_luaL_openlibs(L);
  p_lua_pushstring(L, "12 abc");
  p_lua_pushstring(L, "\nsecond line\n");
  n = p_io_file_write(L, fp, 0);
  print_top(L, n);
  p_lua_settop(L, 0);
  rewind(fp);
  p_lua_pushstring(L, "*n");
  p_lua_pushstring(L, "*l");
  p_lua_pushstring(L, "*l");
  p_lua_pushstring(L, "*l");
  n = p_io_file_read(L, fp, 0);
  print_top(L, n);
  p_lua_settop(L, 0);
  p_lua_pushstring(L, p_io_stdfile(L, GCROOT_IO_OUTPUT_ID) ? "stdout ok" : "stdout NULL");
  print_top(L, 1);
  fclose(fp);
  remove("abi_test.tmp");
  run(L, "io.stdout:flush()", 17, "=flush");
  p_lua_close(L);
  return 0;
}

/* Try to load bytecode through the C API with each mode.
** The test DLL must reject all of them.
*/
static int bytecode_test(void)
{
  int (*p_luaL_loadbufferx)(lua_State *, const char *, size_t, const char *,
			    const char *) = need("luaL_loadbufferx");
  int (*p_luaL_loadstring)(lua_State *, const char *) = need("luaL_loadstring");
  const char *(*p_lua_tolstring)(lua_State *, int, size_t *) =
    need("lua_tolstring");
  static const char *const modes[] = { NULL, "b", "bt", "t" };
  lua_State *L = p_luaL_newstate();
  char *buf = NULL;
  size_t len = 0;
  int i;
  p_luaL_openlibs(L);
  /* Make a dump with string.dump in Lua. */
  {
    const char *mk = "BC = string.dump(function() return 42 end)";
    run(L, mk, strlen(mk), "=mk");
  }
  p_lua_getfield(L, LUA_GLOBALSINDEX, "BC");
  {
    const char *s = p_lua_tolstring(L, -1, &len);
    buf = (char *)malloc(len);
    memcpy(buf, s, len);
  }
  p_lua_settop(L, 0);
  for (i = 0; i < 4; i++) {
    int st = p_luaL_loadbufferx(L, buf, len, "=bc", modes[i]);
    const char *msg = st ? p_lua_tolstring(L, -1, NULL) : "loaded";
    printf("mode %s: status %d: %s\n", modes[i] ? modes[i] : "NULL", st,
	   msg ? msg : "?");
    p_lua_settop(L, 0);
  }
  {
    int st = p_luaL_loadstring(L, buf);
    printf("loadstring: status %d\n", st);
    p_lua_settop(L, 0);
  }
  free(buf);
  p_lua_close(L);
  return 0;
}

int main(int argc, char **argv)
{
  lua_State *L;
  const char *mode = argc > 3 ? argv[3] : "default";
  const char *pre;
  size_t len;
  char *code;
  int st;
  if (argc < 3) {
    fprintf(stderr, "usage: runner <dll> <script.lua> [mode]\n");
    return 2;
  }
  /* A relative name would search the runner directory first. */
  {
    char full[MAX_PATH];
    if (!GetFullPathNameA(argv[1], MAX_PATH, full, NULL)) return 2;
    dll = LoadLibraryA(full);
  }
  if (!dll) { fprintf(stderr, "runner: cannot load %s\n", argv[1]); return 2; }
  if (strcmp(argv[2], "--exports") == 0 && argc > 3)
    return check_exports(argv[3]);
  p_luaL_newstate = need("luaL_newstate");
  p_luaL_openlibs = need("luaL_openlibs");
  p_luaL_loadbuffer = need("luaL_loadbuffer");
  p_lua_pcall = need("lua_pcall");
  p_lua_getfield = need("lua_getfield");
  p_lua_setfield = need("lua_setfield");
  p_lua_insert = need("lua_insert");
  p_lua_settop = need("lua_settop");
  p_lua_createtable = need("lua_createtable");
  p_lua_pushcclosure = need("lua_pushcclosure");
  p_lua_pushstring = need("lua_pushstring");
  p_lua_close = need("lua_close");
  if (strcmp(argv[2], "--abi") == 0)
    return abi_test();
  if (strcmp(argv[2], "--bytecode") == 0)
    return bytecode_test();

  L = p_luaL_newstate();
  p_luaL_openlibs(L);
  if (getenv("NOITA_IMPORTS")) reg_noita(L, getenv("NOITA_IMPORTS"));
  if (strcmp(mode, "interp") == 0)
    pre = "jit.off()";
  else if (strcmp(mode, "hot") == 0)
    pre = "jit.opt.start('hotloop=1','hotexit=1')";
  else
    pre = "";
  run(L, pre, strlen(pre), "=prelude");
  code = readfile(argv[2], &len);
  st = run(L, code, len, "=case");
  run(L, "io.stdout:flush()", 17, "=flush");
  p_lua_close(L);
  free(code);
  return st ? 1 : 0;
}
