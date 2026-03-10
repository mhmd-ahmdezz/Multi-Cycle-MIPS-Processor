.data 

.text 
# $s0 = base address , $s1 = i , $t0 = size of the array
addi $s0 , $0 , 160
addi $s1 , $0 , 0
addi $t0 , $0 , 5
for : beq  $s1 , $t0 , done
      add  $t1 , $0  , $s1  # $t1 = $s1 = i
      add  $t1 , $t1 , $t1  # $t1 = 2i
      add  $t1 , $t1 , $s1  # $t1 = 3i
      add  $t2 , $0  , $s1  # $t2 = i
      add  $t2 , $t2 , $t2  # $t2 = 2i
      add  $t2 , $t2 , $t2  # $t2 = 4i
      add  $t2 , $t2 , $s0  # $t2 = base + 4i
      sw   $s1 , 0 ($t2)
      addi $s1 , $s1 , 1
      j for
done : lw  $t4 , 16 ($s0) 