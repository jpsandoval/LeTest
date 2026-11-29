Class {
	#name : 'FileouterV2',
	#superclass : 'Fileouter',
	#category : 'LeTest-Core',
	#package : 'LeTest',
	#tag : 'Core'
}

{ #category : 'private - writing' }
FileouterV2 >> addFullClass: aClass [
    | testMethods testMethod currentClass |

    currentClass := aClass.
    testMethods := #().

    [ currentClass notNil
        and: [ currentClass ~= TestCase
        and: [ testMethods isEmpty ] ] ] whileTrue: [
            testMethods := currentClass methods select: [ :method |
                method selector beginsWith: 'test'
            ].
            currentClass := currentClass superclass.
        ].

    testMethods ifEmpty: [ self raise:'no test found'].

    testMethod := testMethods atRandom.

    behaviors add: aClass instanceSide.
    methods add: testMethod.
]
