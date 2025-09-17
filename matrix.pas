unit matrix;
{$mode ObjFPC}{$H+}
interface

uses math;

const
   max=1000;
type
  list=array[1..max] of double;
  vec=object
        public
          m:longint;
          data:list;
          procedure init(a:longint);
          procedure print;
  end;
  mat=object
        private
          n:longint;
          data:array[1..max] of vec;
        public
          procedure init;
          procedure addvec(l:vec);
          procedure row_swap(a,b:longint);
          procedure row_replacement(a,b:longint;k:double);//row_a=row_a+row_b*k
          function rref:mat;
          function if_basic_element(l:longint):boolean;
          procedure print;
  end;

implementation
procedure vec.init(a:longint);
begin
  fillchar(data,sizeof(data),0);
  m:=a;
end;
procedure mat.init;
begin
  n:=0;
end;
procedure mat.addvec(l:vec);
begin
  if (n<>0) then
    if (data[n].m<>l.m) then
      begin
        writeln('mat.addvec: Operation Illegal!');
        exit;
      end;
  inc(n);
  data[n].init(0);
  data[n]:=l;
end;
procedure mat.row_swap(a,b:longint);
  var
    i:longint;
    t:double;
begin
  for i:=1 to n do
    begin
      t:=data[i].data[a];
      data[i].data[a]:=data[i].data[b];
      data[i].data[b]:=t;
    end;
end;
procedure mat.row_replacement(a,b:longint;k:double);
  var
    i:longint;
begin
  for i:=1 to n do
    data[i].data[a]:=data[i].data[a]+data[i].data[b]*k;
end;
function mat.rref:mat;
  var
    i,j,m,l:longint;
    v:vec;
    b:boolean;
begin
  rref.init;
  m:=data[1].m;
  for i:=1 to n do
    rref.addvec(data[i]);
  j:=1;
  l:=1;
  while (j<=m-1)and(l<=n) do
    begin
      b:=true;
      while b and (l<=n) do
        begin
          v:=rref.data[l];
          i:=j;
          while b and (i<=v.m) do
            begin
              if v.data[i]=0.00 then inc(i)
              else b:=false;
            end;
          inc(l);
        end;
      if b then break;
      if (i<>j) then rref.row_swap(i,j);
      v:=rref.data[l-1];
      for i:=j+1 to m do
        rref.row_replacement(i,j,-v.data[i]/v.data[j]);
      inc(j);
    end;
  i:=m;
  while (i>=1) do
    begin
      j:=1;
      while (rref.data[j].data[i]=0.00) and (j<=n) do inc(j);
      if j<=n then
        begin
          for l:=j+1 to n do
            rref.data[l].data[i]:=rref.data[l].data[i]/rref.data[j].data[i];
          rref.data[j].data[i]:=1.0;
          for l:=1 to i-1 do
            rref.row_replacement(l,i,-rref.data[j].data[l]);
        end;
      dec(i);
    end;
end;
procedure mat.print;
var
  i,j,m:longint;
begin
  m:=0;
  for i:=1 to n do
    if data[i].m>m then m:=data[i].m;
  for i:=1 to m do
    begin
      for j:=1 to n do
        write(data[j].data[i]:0:10,' ');
      writeln;
    end;
  writeln;
end;
procedure vec.print;
var
  i:longint;
begin
  for i:=1 to m do
    writeln(data[i]:0:10);
end;

function mat.if_basic_element(l:longint):boolean;
var
  v:vec;
  i,j:longint;
begin
  if (l>n)or(l<0) then
    begin
      writeln('mat.if_basic_element: Operation Illegal!');
      exit;
    end;
  v.init(data[1].m);
  v:=rref.data[l];
  i:=1;
  while (v.data[i]=0.00)and(i<=v.m) do inc(i);
  if (i>v.m) then exit(false);
  if v.data[i]<>1.00 then exit(false);
  if_basic_element:=true;
  for j:=1 to l-1 do
    if rref.data[j].data[i]<>0.00 then exit(false);
end;
end.

