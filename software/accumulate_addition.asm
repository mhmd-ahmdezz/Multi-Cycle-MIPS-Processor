.data 

.text

addi $s0 , $0  , 10
addi $a0 , $s0 , 0
addi $v0 , $0  , 0
addi $t0 , $0  , 0
jal sum
addi $s1 , $v0 , 0
j done 
sum : beq  $a0 , $t0 , return
      add  $v0 , $v0 , $a0 
      addi $a0 , $a0 , -1 
      j sum
return : jr $ra 
done :
