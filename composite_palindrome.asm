section .data
    ; initializez len cu 0
    len: dd 0
    ; initializez best_len cu 0
    best_len: dd 0
    ; lngst_str are dimensiunea de 10(dim maxima a unui sir) ori
    ; 15 (nr maxim de cuvinte din strs) + 1 (terminator de sir)
    best_str: times 151 db 0
    ; temp_str are dimensiunea de 10(dim maxima a unui sir) ori
    ; 15 (nr maxim de cuvinte din strs) + 1 (terminator de sir)
    temp_str: times 151 db 0
    ; ptrStrs = input pointer
    ptr_strs: dd 0
    ; curr_len = lungimea palindromului curent
    curr_len: dd 0

section .text
global check_palindrome
global composite_palindrome
extern malloc

check_palindrome:
    ; create a new stack frame
    enter 0, 0
    xor eax, eax
    push esi
    push ebx
    push edi
    ; primul argument, esi = str
    mov esi, [ebp + 8]
    ; al doilea argument, edx = len
    mov edx, [ebp + 12]
    push edx
    ; eax o sa fie len/2
    mov eax, edx
    ; impart la 2 pentru a afla jumatatea sirului
    xor edx, edx
    ; impart la 2
    mov ecx, 2
    div ecx
    ; ecx = index
    pop edx
    ; initializez counter
    mov ecx, 0
    ; scad din edx 1 deoarece numararea incepe de la 0
    sub edx, 1

loop_str:
    cmp ecx, eax
    jge is_palindrome

    ; pun valoarea de la indexul ecx (de la inceputul sirului)
    movzx edi, byte [esi + ecx]
    ; pun valoarea de la indexul edx (de la final)
    movzx ebx, byte [esi + edx]

    cmp edi, ebx
    jne not_palindrome

    ; cresc counter de la inceput
    add ecx, 1
    ; scad counter de la final
    sub edx, 1
    jmp loop_str

not_palindrome:
    ; nu e palindrom
    mov eax, 0
    jmp end

is_palindrome:
    ; e palindrom
    mov eax, 1
    jmp end

end:
    pop edi
    pop ebx
    pop esi
    leave
    ret

composite_palindrome:
    ; create a new stack frame
    enter 0, 0
    xor eax, eax
    push esi
    push edi
    ; primul argument, esi = strs
    mov esi, [ebp + 8]
    ; al doilea argument, edi = len
    mov edi, [ebp + 12]

    mov [ptr_strs], esi
    mov [len], edi
    ; initializez cu 0 la inceput
    mov dword [best_len], 0
    ; initializez cu 0 la inceput
    mov dword [curr_len], 0

    push dword [curr_len]
    ; incep cautarea cu index = 0
    push dword 0
    call backtrack
    ; dau restore la stack
    add esp, 8

    mov ecx, [best_len]
    ; +1 pentru terminator de sir
    add ecx, 1
    push ecx
    call malloc
    ; dau restore la stack
    add esp, 4
    mov edi, eax
    ; incarc in esi adresa lui best_str
    lea esi, [best_str]

copy_best_pal:
    ; copiez caracter cu caracter palindromul
    movzx ecx, byte [esi]
    mov [edi], cl
    ; avansez pointer la primul string pe care il compar
    add esi, 1
    ; avansez pointer la best_str
    add edi, 1
    ; daca nu s-a ajuns la terminator, continui sa copiez
    cmp ecx, 0
    jne copy_best_pal

    jmp end_palindrome

backtrack:
    ; create a new stack frame
    enter 0, 0
    push ebx
    push esi
    push edi
    ; primul argument, ebx = index
    mov ebx, [ebp + 8]
    ; al doilea argument, edx = curr_len
    mov ecx, [ebp + 12]

    cmp ebx, [len]
    jne get_more

    ; verific daca temp_str e palindrom
    ; salvez curr_len
    push ecx
    push ecx
    lea eax, [temp_str]
    push eax
    call check_palindrome
    ; dau restore la stack
    add esp, 8
    pop ecx

    ; in eax o sa am rezultatul apelului check_palindrome
    ; daca nu e palindrom, se termina cautarea
    cmp eax, 0
    je end_search

    ; compar lungimea palindromului curent cu lungimea celui mai lung palindrom
    ; de pana acum
    cmp ecx, [best_len]
    jg update_pal
    jne end_search

    lea esi, [temp_str]
    lea edi, [best_str]

compare_lex:
    movzx eax, byte [esi]
    movzx ebx, byte [edi]
    cmp eax, ebx
    jg end_search
    jl update_pal

    ; verific daca am ajuns la terminatorul de sir
    cmp eax, 0
    je end_search

    ; daca n-am ajuns, avansez la urmatorul caracter
    ; din fiecare din cele 2 string-uri pe care le compar
    add esi, 1
    ; avansez al doilea string
    add edi, 1
    jmp compare_lex

update_pal:
    ; salvez in best_len lungimea noului palindrom
    mov [best_len], ecx
    lea esi, [temp_str]
    lea edi, [best_str]
    mov ecx, [best_len]
    ; verific daca lungimea palindromului e 0 (sirul e gol)
    cmp ecx, 0
    je add_terminator

copy_pal:
    movzx eax, byte [esi]
    mov [edi], al
    ; trec la urmatorul caracter
    add esi, 1
    ; trec la urmatorul caracter
    add edi, 1
    ; scad counter
    sub ecx, 1
    ; verific daca inca sunt caractere de copiat
    cmp ecx, 0
    jnz copy_pal

add_terminator:
    ; adaug terminatorul de sir
    mov byte [edi], 0

end_search:
    jmp end_function

get_more:
    ; salvez curr_len
    push ecx
    ; sar cuvantul
    mov edx, ebx
    ; creez next_index = index + 1
    add edx, 1
    push ecx
    push edx
    call backtrack
    ; dau restore la stack
    add esp, 8
    pop ecx

    mov eax, [ptr_strs]
    ; pointer la cuvantul curent
    mov eax, [eax + ebx*4]
    ; pozitia de unde incep sa adaug
    lea edi, [temp_str + ecx]

    push ecx
    ;push eax

append:
    ; incarc urmatorul caracter din cuvant
    movzx edx, byte [eax]
    ; verific daca e terminator de sir
    cmp edx, 0
    je done_app
    mov [edi], dl
    ; avansez pointer-ul din edi
    add edi, 1
    ; avansez pointer-ul din sursa
    add eax, 1
    ; cresc lungimea palindromului curent
    add ecx, 1
    jmp append

done_app:
    ; adaug terminatorul de sir pentru temp_str
    mov byte [edi], 0 
    mov edx, ebx
    ; cresc indexul
    add edx, 1
    push ecx
    push edx
    call backtrack
    ; dau restore la stack
    add esp, 8
  ;  pop eax
    pop ecx
    jmp end_function

end_function:
    pop edi
    pop esi
    pop ebx
    leave
    ret

end_palindrome:
    pop edi
    pop esi
    leave
    ret
