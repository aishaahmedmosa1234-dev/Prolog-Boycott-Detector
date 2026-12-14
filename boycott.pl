
%% ============================================================
%%  boycott.pl  -  Rules of the Boycott Product Checker
%%  The facts (product, boycotted, alternative, image)
%%  are stored in products.pl
%% ============================================================
 
:- encoding(utf8).
 
% Remember the folder of this file (needed to save products.pl).
:- dynamic base_dir/1.
:- prolog_load_context(directory, Dir), asserta(base_dir(Dir)).
 
:- ensure_loaded('products.pl').
 
 
%% ============================================================
%%  1. BASIC RULES
%% ============================================================
 
known_product(P) :-                 % the product exists
    product(P, _, _).
 
is_boycotted(P) :-                  % it has a boycotted/1 fact
    known_product(P),
    boycotted(P).
 
is_safe(P) :-                       % exists and is NOT boycotted
    known_product(P),
    \+ boycotted(P).                % negation as failure
 
display_name(P, Name) :-            % id -> display name
    product(P, Name, _).
 
image_of(P, File) :-                % image file, or the default one
    image(P, File), !.
image_of(_, 'no_image.png').
 
 
%% ============================================================
%%  2. ALTERNATIVES
%% ============================================================
 
% safe_alternatives(+P, -List): the NOT boycotted alternatives of P
safe_alternatives(P, List) :-
    findall(A, (alternative(P, A), is_safe(A)), Raw),
    list_to_set(Raw, List).
 
% alternative_count(+P, -Count): uses length/2
alternative_count(P, Count) :-
    safe_alternatives(P, Alts),
    length(Alts, Count).
 
 
%% ============================================================
%%  3. MAIN RULE CALLED BY THE GUI
%% ============================================================
 
% check_product(+P, -Status, -Alts, -Img)
%   Status = boycotted | safe | unknown
 
check_product(P, unknown, [], 'no_image.png') :-
    \+ known_product(P), !.
 
check_product(P, boycotted, Alts, Img) :-
    is_boycotted(P), !,
    safe_alternatives(P, Alts),
    image_of(P, Img).
 
check_product(P, safe, [], Img) :-
    image_of(P, Img).
 
 
%% ============================================================
%%  4. LISTS FOR THE GUI
%% ============================================================
 
% all_products(-List): list of Id-Name-Category
all_products(List) :-
    findall(P-N-C, product(P, N, C), List).
 
% products_in(+Category, -List): list of Id-Name
products_in(Category, List) :-
    findall(P-N, product(P, N, Category), List).
 
% find_by_name(+Name, -Id)
find_by_name(Name, P) :-
    product(P, Name, _), !.
 
% sorted_products(-Ids): all product ids sorted by name (A-Z).
% This is the list the user chooses from.
sorted_products(Ids) :-
    findall(Key-Id,
            ( product(Id, Name, _), normalize_text(Name, Key) ),
            Pairs),
    keysort(Pairs, Sorted),
    findall(Id, is_member(_-Id, Sorted), Ids).
 
% all_categories(-Cats): the categories without duplicates (A-Z)
all_categories(Cats) :-
    findall(C, product(_, _, C), All),
    sort(All, Cats).
 
% normalize_text(+Text, -Norm): "Coca-Cola" -> cocacola
normalize_text(Text, Norm) :-
    atom_string(Text, S0),
    string_lower(S0, S1),
    string_codes(S1, Codes),
    include(alnum_code, Codes, Kept),
    atom_codes(Norm, Kept).
 
alnum_code(C) :- code_type(C, alnum).
 
% product_key(?P, -Key): normalized id or normalized name
product_key(P, Key) :-
    product(P, Name, _),
    (   normalize_text(P, Key)
    ;   normalize_text(Name, Key)
    ).
 
 
%% ============================================================
%%  5. COURSE LIST FUNCTIONS
%%  (matching, length, member, append, conc, del, subset)
%% ============================================================
 
% --- matching: take a term apart with = ---
matching_product(ProductCategoryPair, Category) :-
    ProductCategoryPair = product(P, _, Category),
    is_boycotted(P).
 
% --- length: used in alternative_count/2 ---
 
% --- member (own definition) ---
is_member(X, [X|_]).
is_member(X, [_|Tail]) :-
    is_member(X, Tail).
 
is_member_alternative(Alt, P) :-
    safe_alternatives(P, Alts),
    is_member(Alt, Alts).
 
% --- append ---
merge_lists(List1, List2, CombinedList) :-
    append(List1, List2, CombinedList).
 
% --- conc (concatenation) ---
conc([], L, L).
conc([X|L1], L2, [X|L3]) :-
    conc(L1, L2, L3).
 
combine_two_alternatives(P1, P2, AllAlts) :-
    safe_alternatives(P1, Alts1),
    safe_alternatives(P2, Alts2),
    conc(Alts1, Alts2, AllAlts).
 
% --- del: delete one element from a list ---
del(X, [X|Tail], Tail).
del(X, [Y|Tail], [Y|Tail1]) :-
    del(X, Tail, Tail1).
 
% del_all(+X, +List, -Result): delete every occurrence of X
del_all(X, List, Result) :-
    (   once(del(X, List, List1))
    ->  del_all(X, List1, Result)
    ;   Result = List
    ).
 
% --- subset ---
my_subset([], _).
my_subset([X|Tail], Set) :-
    is_member(X, Set),
    my_subset(Tail, Set).
 
alternatives_subset(P, Sub) :-
    safe_alternatives(P, Alts),
    my_subset(Sub, Alts),
    Sub \= [].
 
 
%% ============================================================
%%  6. ADMIN RULES  (assert / retract, then save products.pl)
%% ============================================================
 
% product_exists(+Id, +Name): same id or same normalized name
product_exists(Id, Name) :-
    (   known_product(Id)
    ;   normalize_text(Name, K),
        product_key(_, K)
    ), !.
 
% add_product(+Id, +Name, +Category, +IsBoycotted, +ImgFile)
add_product(Id, Name, Category, IsBoycotted, ImgFile) :-
    \+ product_exists(Id, Name),
    assertz(product(Id, Name, Category)),
    (   IsBoycotted == true
    ->  assertz(boycotted(Id))
    ;   true
    ),
    assertz(image(Id, ImgFile)),
    save_db.
 
% add_alternative(+BoycottedId, +SafeId)
add_alternative(B, Alt) :-
    B \== Alt,
    is_boycotted(B),
    is_safe(Alt),
    \+ alternative(B, Alt),
    assertz(alternative(B, Alt)),
    save_db.
 
% add_alternative_to_all(+SafeId, +ListOfBoycottedIds)
% Used when a new safe product replaces several boycotted ones.
% my_subset/2 checks that every id in the list is really boycotted.
add_alternative_to_all(Alt, Bs) :-
    findall(B, is_boycotted(B), AllBoycotted),
    my_subset(Bs, AllBoycotted),
    forall(is_member(B, Bs), add_alternative(B, Alt)).
 
% set_boycott_status(+Id, +true/false)
set_boycott_status(P, true) :-
    known_product(P),
    (   boycotted(P) -> true ; assertz(boycotted(P)) ),
    save_db.
set_boycott_status(P, false) :-
    known_product(P),
    retractall(boycotted(P)),
    save_db.
 
% delete_product(+Id): remove the product and ALL its data
delete_product(P) :-
    known_product(P),
    retractall(product(P, _, _)),
    retractall(boycotted(P)),
    retractall(image(P, _)),
    retractall(alternative(P, _)),
    remove_from_alternatives(P),
    save_db.
 
% remove P from the alternative lists of the other products
remove_from_alternatives(P) :-
    findall(Q, alternative(Q, P), Qs0),
    sort(Qs0, Qs),
    forall(is_member(Q, Qs), remove_alt(Q, P)).
 
remove_alt(Q, P) :-
    findall(A, alternative(Q, A), List),
    del_all(P, List, NewList),              % course function del
    retractall(alternative(Q, _)),
    forall(is_member(A, NewList), assertz(alternative(Q, A))).
 
 
%% ============================================================
%%  7. SAVING THE DATABASE TO products.pl
%% ============================================================
 
save_db :-
    base_dir(Dir),
    atom_concat(Dir, '/products.pl', File),
    setup_call_cleanup(
        open(File, write, Out, [encoding(utf8)]),
        write_db(Out),
        close(Out)).
 
write_db(Out) :-
    format(Out, ":- encoding(utf8).~n", []),
    format(Out, ":- dynamic product/3, boycotted/1, alternative/2, image/2.~n", []),
    format(Out, ":- discontiguous product/3, boycotted/1, alternative/2, image/2.~n~n", []),
    forall(product(P, N, C), write_product(Out, P, N, C)).
 
write_product(Out, P, N, C) :-
    format(Out, "~q.~n", [product(P, N, C)]),
    (   boycotted(P) -> format(Out, "~q.~n", [boycotted(P)]) ; true ),
    forall(alternative(P, A), format(Out, "~q.~n", [alternative(P, A)])),
    forall(image(P, F), format(Out, "~q.~n", [image(P, F)])),
    nl(Out).
 
 
%% ============================================================
%%  8. DATA CHECKS (for testing only)
%% ============================================================
 
bad_alternative(P, A) :-            % alternative that is unknown or boycotted
    alternative(P, A),
    ( \+ known_product(A) ; boycotted(A) ).
 
no_alternative(P) :-                % boycotted product without alternatives
    is_boycotted(P),
    safe_alternatives(P, []).
 
missing_image(P) :-                 % product without an image fact
    product(P, _, _),
    \+ image(P, _).