.data 

.text 
#$s0 = sum , $s1 = i
addi $s0,$0,0 #sum = 0
addi $s1,$0,0 #i = 0
addi $t0,$0,10 # $t0 = 10
for : beq  $s1,$t0,done
      add  $s0,$s0,$s1 # sum = sum + i   
      addi $s1,$s1,1   # i   = i + 1
      j for 
done: