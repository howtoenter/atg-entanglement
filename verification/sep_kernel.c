/* Dyadic interval operations used in the separable-channel proof.
   The driver checks worst-case bounds before passing each input. */
#if defined(_WIN32)
#define PUBLIC __declspec(dllexport)
#else
#define PUBLIC
#endif
typedef signed long long I;
typedef __int128 W;
typedef struct { I m, r; } Ball;
typedef struct { W m, r; } Acc;
_Static_assert(sizeof(I)==8 && sizeof(int)==4 && sizeof(W)==16, "integer widths");
_Static_assert(sizeof(Ball)==16 && sizeof(Acc)==32, "structure sizes");
static I mag(I x) {return x<0 ? -x:x;}

/* Products are indexed by sums of monomials, with a separate map on each
   index. Contributions have a common denominator until the final division. */
PUBLIC void product(Acc *out, int n, int start, int end, const Ball *x, int p,
                    const Ball *y, int q, const int *where, int sign) {
    for (int i=0; i<p; i++) for (int j=0; j<q; j++) {
        int index=where[i*q+j];
        if (index<start || index>=end) continue;
        Acc *row=out+(index-start)*n;
        for (int k=0; k<p; k++) {
            Ball a=x[i*p+k];
            if (!(a.m|a.r)) continue;
            I am=sign*a.m, ar=a.r, ae=mag(a.m)+a.r;
            const Ball *v=y+j*q;
            const int *col=where+k*q;
            for (int l=0; l<q; l++) {
                Ball b=v[l];
                if (!(b.m|b.r)) continue;
                Acc *z=row+col[l];
                z->m+=(W)am*b.m;
                z->r+=(W)ar*mag(b.m)+(W)ae*b.r;
            }
        }
    }
}

/* Round the centre to an integer and increase the radius by its displacement.
   Division with remainder on positive integers suffices. */
PUBLIC int pack(const Acc *in, Ball *out, int n, int shift) {
    W d=(W)1<<shift;
    for(int i=0;i<n;i++) {
        W v=in[i].m<0?-in[i].m:in[i].m;
        W m=(v+d/2)>>shift;
        W gap=v-m*d;
        W r=(in[i].r+(gap<0?-gap:gap)+d-1)>>shift;
        if(m+r>=((W)1<<62))return 1;
        out[i].m=(I)(in[i].m<0?-m:m);
        out[i].r=(I)r;
    }
    return 0;
}

/* Each row addition implements one step of a binomial substitution. */
static void cascade(W *v, int n, const int *pairs, int length) {
    for(int t=0;t<length;t++) {
        W *a=v+pairs[2*t]*n;
        W *b=v+pairs[2*t+1]*n;
        for(int j=0;j<n;j++)a[j]+=b[j];
    }
}

/* Return the number of negative coefficients. If there are any, expose
   every signed integer to Python as (truncated quotient, remainder).
   Storage for each scratch entry is two 64-bit words, aligned to 16. */
PUBLIC int check_order(const I *in, int n, const int *left, const int *right,
                       int length, W *a, W *b, I *encoded) {
    for(int i=0;i<n*n;i++) a[i]=in[i];
    cascade(a,n,left,length);
    for(int i=0;i<n;i++)for(int j=0;j<n;j++)b[j*n+i]=a[i*n+j];
    cascade(b,n,right,length);
    int count=0;
    for(int i=0;i<n*n;i++) count+=(b[i]<0);
    if(!count)return 0;
    const W d=(W)1<<55;
    for(int i=0;i<n;i++)for(int j=0;j<n;j++) {
        W x=b[j*n+i];
        if(x>=((W)1<<117)||x<=-((W)1<<117))return -1;
        encoded[2*(i*n+j)]=(I)(x/d);
        encoded[2*(i*n+j)+1]=(I)(x%d);
    }
    return count;
}
