/* Small load generator and benchmark for the VisionFive 2 Lite.
 * Build: gcc -O2 gpubench.c -o gpubench -lEGL -lGLESv2
 * Use:   gpubench gpu SECS   full-HD texture copies per second, offscreen (no compositor, no display)
 *        gpubench cpu SECS   memory copy speed of one core
 * GPU runs need PVR_I_WANT_A_BROKEN_VULKAN_DRIVER=1 (set by env.d in a login shell). Unlock the
 * screen first: the lock screen also uses the GPU. */
#include <EGL/egl.h>
#include <EGL/eglext.h>
#include <GLES2/gl2.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec/1e9;}
static GLuint sh(GLenum k,const char*s){GLuint o=glCreateShader(k);glShaderSource(o,1,&s,0);glCompileShader(o);GLint r;glGetShaderiv(o,GL_COMPILE_STATUS,&r);if(!r)puts("shader error");return o;}
int main(int c,char**v){if(c<3){puts("usage: gpubench gpu|cpu SECS");return 2;}double secs=atof(v[2]);long n=0;
 if(!strcmp(v[1],"cpu")){size_t z=64<<20;char*a=malloc(z),*b=malloc(z);memset(a,1,z);memset(b,2,z);double e=now()+secs;while(now()<e){memcpy(a,b,z);__asm__ volatile(""::"r"(a):"memory");n++;}printf("cpu %.0f MB/s copied\n",n*64/secs);return 0;}
 EGLDisplay d=eglGetPlatformDisplay(EGL_PLATFORM_SURFACELESS_MESA,EGL_DEFAULT_DISPLAY,0);EGLint a,b;if(!eglInitialize(d,&a,&b)){puts("egl init failed");return 1;}
 eglBindAPI(EGL_OPENGL_ES_API);EGLint ca[]={EGL_RENDERABLE_TYPE,EGL_OPENGL_ES2_BIT,EGL_SURFACE_TYPE,0,EGL_NONE},n1;EGLConfig cf;eglChooseConfig(d,ca,&cf,1,&n1);
 EGLint xa[]={EGL_CONTEXT_CLIENT_VERSION,2,EGL_NONE};EGLContext x=eglCreateContext(d,n1?cf:0,0,xa);eglMakeCurrent(d,0,0,x);printf("%s\n",glGetString(GL_RENDERER));
 GLuint t[2],f[2];for(int i=0;i<2;i++){glGenTextures(1,t+i);glBindTexture(GL_TEXTURE_2D,t[i]);glTexImage2D(GL_TEXTURE_2D,0,GL_RGBA,1920,1080,0,GL_RGBA,GL_UNSIGNED_BYTE,0);glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_LINEAR);glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_S,GL_CLAMP_TO_EDGE);glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_T,GL_CLAMP_TO_EDGE);glGenFramebuffers(1,f+i);glBindFramebuffer(GL_FRAMEBUFFER,f[i]);glFramebufferTexture2D(GL_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,t[i],0);}
 GLuint p=glCreateProgram();glAttachShader(p,sh(GL_VERTEX_SHADER,"attribute vec2 a;varying vec2 u;void main(){u=a*.5+.5;gl_Position=vec4(a,0.,1.);}"));glAttachShader(p,sh(GL_FRAGMENT_SHADER,"precision mediump float;varying vec2 u;uniform sampler2D s;void main(){gl_FragColor=texture2D(s,u)*.9+.05;}"));glBindAttribLocation(p,0,"a");glLinkProgram(p);glUseProgram(p);
 float q[]={-1,-1,1,-1,-1,1,1,1};glVertexAttribPointer(0,2,GL_FLOAT,0,0,q);glEnableVertexAttribArray(0);glViewport(0,0,1920,1080);
 double e=now()+secs;while(now()<e){glBindFramebuffer(GL_FRAMEBUFFER,f[n&1]);glBindTexture(GL_TEXTURE_2D,t[!(n&1)]);glDrawArrays(GL_TRIANGLE_STRIP,0,4);glFinish();n++;}
 printf("gpu %.1f full-HD copies/s, gl error %x\n",n/secs,glGetError());}
