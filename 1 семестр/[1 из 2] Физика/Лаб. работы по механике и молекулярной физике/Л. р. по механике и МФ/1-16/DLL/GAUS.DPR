library Gaus;

{ Important note about DLL memory management: ShareMem must be the
  first unit in your library's USES clause AND your project's (select
  Project-View Source) USES clause if your DLL exports any procedures or
  functions that pass strings as parameters or function results. This
  applies to all strings passed to and from your DLL--even those that
  are nested in records and classes. ShareMem is the interface unit to
  the BORLNDMM.DLL shared memory manager, which must be deployed along
  with your DLL. To avoid using BORLNDMM.DLL, pass string information
  using PChar or ShortString parameters. }

uses
  SysUtils,
  Classes;

Const
Lim1:array[1..121]of real=
         (-0.6 ,-0.59,-0.58,-0.57,-0.56,-0.55,-0.54,-0.53,-0.52,-0.51,-0.5,
          -0.49,-0.48,-0.47,-0.46,-0.45,-0.44,-0.43,-0.42,-0.41,-0.4,-0.39,
          -0.38,-0.37,-0.36,-0.35,-0.34,-0.33,-0.32,-0.31,-0.3,-0.29,-0.28,
          -0.27,-0.26,-0.25,-0.24,-0.23,-0.22,-0.21,-0.2,-0.19,-0.18,-0.17,
          -0.16,-0.15,-0.14,-0.13,-0.12,-0.11,-0.1,-0.09,-0.08,-0.07,-0.06,
          -0.05,-0.04,-0.03,-0.02,-0.01,0    ,0.01,0.02,0.03,0.04,0.05,0.06,
          0.07,0.08,0.09,0.1,0.11,0.12,0.13,0.14,0.15,0.16,0.17,0.18,0.19,0.2,
          0.21,0.22,0.23,0.24,0.25,0.26,0.27,0.28,0.29,0.3,0.31,0.32,0.33,0.34,
          0.35,0.36,0.37,0.38,0.39,0.4,0.41,0.42,0.43,0.44,0.45,0.46,0.47,0.48,
          0.49,0.5,0.51,0.52,0.53,0.54,0.55,0.56,0.57,0.58,0.59,0.6);
         Lim2:array[1..121]of word=
         (2,5,8,11,15,20,25,31,38,46,54,64,75,88,102,118,136,156,178,202,
         229,259,292,328,368,411,458,509,565,625,690,760,835,915,1001,1093,
         1190,1293,1403,1518,1639,1767,1900,2039,2184,2335,2492,2654,2821,
         2993,3169,3350,3535,3723,3914,4108,4304,4501,4700,4900,5100,5300,
         5499,5696,5892,6086,6277,6465,6650,6831,7007,7179,7346,7508,7665,
         7816,7961,8100,8233,8361,8482,8597,8707,8810,8907,8999,9085,9165,
         9240,9310,9375,9435,9491,9542,9589,9632,9672,9708,9741,9771,9798,
         9822,9844,9864,9882,9898,9912,9925,9936,9946,9954,9962,9969,9975,
         9980,9985,9989,9992,9995,9998,10000);


function RandomError:Real;export
var temp:byte;
    R:Word;
begin
Randomize;
temp:=1;
R:=Random(9999)+1;
while R>Lim2[temp] do inc(temp);
RandomError:=Lim1[temp]*pi/180;
end;

exports
 RandomError;

{$R *.RES}

begin


end.
