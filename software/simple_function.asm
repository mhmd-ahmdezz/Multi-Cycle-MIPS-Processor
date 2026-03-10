.data 


.text 

# $s0 = x , $s1 = y , $s2 = z
addi $s0 , $0 , 1
addi $s1 , $0 , 9
jal sum
sub $s2 , $s2 , $s1
j done

sum: add $s2 , $s0 , $s1
     jr $ra
done :