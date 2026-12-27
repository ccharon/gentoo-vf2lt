/* Follows all buffers of the compositor (run as root) and reports when black cache lines appear and vanish.
 * Build: gcc -O2 fbdash.c -o fbdash -I/usr/include/libdrm -ldrm    Use: fbdash CARD SECS MARKERFILE */
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <time.h>
#include <unistd.h>
#include <xf86drm.h>
#include <xf86drmMode.h>
#define NW 120
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec/1e9;}
static struct{uint32_t id,pitch;volatile uint32_t*p;uint8_t on[1080][NW];uint32_t old[1080][NW];}b[8];static int nb;
static char*ts(void){static char t[16];time_t n=time(0);strftime(t,16,"%H:%M:%S",localtime(&n));return t;}
int main(int c,char**v){int fd=open(v[1],O_RDWR);drmSetClientCap(fd,DRM_CLIENT_CAP_UNIVERSAL_PLANES,1);drmDropMaster(fd);uint32_t pl=0;
 drmModePlaneRes*r=drmModeGetPlaneResources(fd);for(uint32_t i=0;i<r->count_planes&&!pl;i++){drmModePlane*q=drmModeGetPlane(fd,r->planes[i]);if(q->fb_id){drmModeFB2*f=drmModeGetFB2(fd,q->fb_id);if(f&&f->width>1000)pl=q->plane_id;}}
 double end=now()+atof(v[2]);char mk[64]="",cur[64]="start";long nzero=0,wzero=0;long born=0,died=0,flips=0,sc=0,quiet=0,shown=0;uint32_t last=0;int first=1;
 #define REP() printf("%-22s scans %4ld flips %4ld | new %4ld (of these %ld without any flip since the last scan)  gone %4ld\n",cur,sc,flips,born,quiet,died)
 while(now()<end){
  FILE*mf=fopen(v[3],"r");if(mf){if(fgets(mk,64,mf))mk[strcspn(mk,"\n")]=0;fclose(mf);}if(strcmp(mk,cur)){REP();strcpy(cur,mk);born=died=flips=sc=quiet=shown=0;}
  for(int i=0;i<nb+!nb;i++){int moved=0;
   for(int j=0;j<1080;j++){if(j%90==0){drmModePlane*q=drmModeGetPlane(fd,pl);uint32_t id=q->fb_id;drmModeFreePlane(q);
     if(id&&id!=last){last=id;flips++;moved=1;int k;for(k=0;k<nb;k++)if(b[k].id==id)break;if(k==nb&&nb<8){drmModeFB2*f=drmModeGetFB2(fd,id);if(!f||!f->handles[0]){puts("root?");return 1;}struct drm_mode_map_dumb m={.handle=f->handles[0]};drmIoctl(fd,DRM_IOCTL_MODE_MAP_DUMB,&m);b[k].p=mmap(0,(size_t)f->pitches[0]*1080,PROT_READ,MAP_SHARED,fd,m.offset);b[k].id=id;b[k].pitch=f->pitches[0]/4;nb++;}}}
    if(j<1||j>1078||i>=nb)continue;
    #define P(X,Y) (b[i].p[(Y)*b[i].pitch+(X)]&0xffffff)
    for(int k=0;k<NW;k++){int X=k*16,z=0;uint32_t was=b[i].old[j][k];b[i].old[j][k]=P(X+7,j);if(!P(X+7,j)&&!P(X,j)&&!P(X+15,j)){uint32_t a=P(X+7,j-1);z=a&&a==P(X+7,j+1);}
     if(z!=b[i].on[j][k]){b[i].on[j][k]=z;if(z){born++;if(!moved)quiet++;if(!first&&shown<400){shown++;(printf("%s + buffer %d x %d y %d around %06x before %06x flip %ld\n",ts(),i,X,j,P(X+7,j-1),was,flips),was?(nzero++):(wzero++),fflush(stdout));}}else died++;}}}
   sc++;first=0;}}
 REP();printf("dashes: place was black before %ld, had another colour before %ld\n",wzero,nzero);printf("%d buffers\n",nb);}
